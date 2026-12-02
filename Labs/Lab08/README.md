# Lab 8 – Hybrid Project: Traditional + AI

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

Script: `Lab08_hybrid_traditional_AI.m`. This is the teacher's pipeline: K-means colour segmentation (traditional) → SqueezeNet classification (AI). I added a fixed seed, code that saves the figures, **top-5 predictions**, and a comparison of the hybrid against the **AI alone** (no segmentation) and against the other cluster, to test whether the combination really improves the result. The code also works with both the old (`squeezenet` + `classify`) and the new (`imagePretrainedNetwork`) MATLAB API.

---

## 1) Image and AI network
Image: `peppers.png` (several red, green and yellow peppers, plus garlic and cabbage, on a dark background). AI model: **SqueezeNet**, a small and fast CNN pre-trained on ImageNet (1000 classes, input 227×227×3).

## 2) Traditional part: K-means colour segmentation
![](fig1_hybrid_pipeline.png)

The image is converted to the **L\*a\*b\*** colour space, and only the colour channels a\* (green–red) and b\* (blue–yellow) are used, so brightness/shadows don't matter. `imsegkmeans` groups all pixels into **2 colour clusters**. The teacher's code assumes cluster 2 is the object. **Cluster 2 covered 27.1 %** of the image. Everything else is set to black, and the result is resized to 227×227 for the network.

## 3–4) AI classification and comparison
![](fig2_comparison_top1.png)

| Input to SqueezeNet | Top-1 | Top-2 | Top-3 |
|---|---|---|---|
| **AI only (original image)** | **bell pepper 41.72 %** ✅ | cucumber 39.55 % | Granny Smith 5.66 % |
| Hybrid (cluster 2 isolated, teacher's version) | sea slug 32.84 % ❌ | piggy bank 24.97 % | jack-o'-lantern 23.49 % |
| Hybrid (cluster 1 isolated) | ladybug 18.90 % ❌ | fig 8.89 % | lemon 6.07 % |

Teacher's output line: `The AI model classified the isolated object as: **sea slug**, Confidence 32.84%`

**Result: in this experiment, the hybrid pipeline made the classification *worse*.**
- The **AI alone** on the full image gave the correct answer (*bell pepper*), and 3 of its top 4 guesses are vegetables or fruit (cucumber, Granny Smith apple, lemon).
- **After segmentation**, the network predicted *sea slug*, *piggy bank* and *jack-o'-lantern* (cluster 2), or *ladybug* (cluster 1). These are wrong, but understandable: red/orange, shiny, rounded shapes on a black background.

---

## Analysis – why didn't the hybrid help here?
1. **The segmentation did not isolate *one object*.** With only 2 colour clusters on an image with many peppers of different colours, a cluster contains pieces of several peppers (all the red parts, for example), with holes and ragged edges. The "object" the network saw is a group of disconnected colour patches, not a pepper.
2. **A black background is unnatural for the network.** SqueezeNet was trained on ImageNet photos with natural backgrounds. Shiny red shapes on black look more like sea creatures under water (*sea slug*) or decorated objects (*jack-o'-lantern*, *piggy bank*) than vegetables. The network also uses **context**, and removing it removed useful information.
3. **Shape information was destroyed.** The mask cuts off stems and splits peppers along colour boundaries, so the typical pepper shape is lost.
4. **The confidence was low in all cases** (max 41.7 %), so the image is hard for SqueezeNet anyway, because it contains many objects. ImageNet images usually contain one main object.

**When does the hybrid idea help?** Traditional pre-processing helps the AI when it isolates **one complete object** and removes **real distractions**: for example, cropping to the object's bounding box (which keeps a natural background) instead of masking to black, or when the background is cluttered with other objects that confuse the classifier. The segmentation must be good enough. A bad segmentation passes its errors on to the AI.

**Improvements I would try:**
- More K-means clusters (e.g. 3–5) and choosing the cluster automatically (e.g. the largest connected region near the centre), instead of assuming cluster 2.
- Clean the mask with morphology (`imfill`, `bwareaopen`, `imclose`) and keep only the largest connected object.
- **Crop** the bounding box of the object instead of setting the background to black, or fill the background with a neutral/blurred version of the image.
- Classify each connected region separately (one pepper at a time).
- Use a stronger network (e.g. ResNet-50) or an object detector (YOLO) that finds and classifies objects in one step.

## Conclusion
A hybrid pipeline is only as good as its weakest stage. In this test, the simple 2-cluster K-means segmentation removed context and shape, so the AI alone (41.7 % *bell pepper*, correct) beat the hybrid (32.8 % *sea slug*, wrong). Combining traditional and AI methods can improve results, but only if the traditional stage really produces a cleaner, more representative input for the network. This has to be checked by **comparing against the AI-only baseline**, as done here.

---

## AI usage
I used Claude (Anthropic) to extend the teacher's code (seed, figure saving, top-5 predictions, the AI-only and other-cluster comparisons, and compatibility with the newer MATLAB API) and to help with the analysis. I ran the script in MATLAB Online, and all predictions and percentages come from my own output.
