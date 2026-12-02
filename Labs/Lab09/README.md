# Lab 9 – Image Preprocessing and Segmentation without AI (Tire Stud Detector)

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

Script: `tire_stud_detector.m`, based on the teacher's skeleton. Images: `studded_tire.jpeg` and `summer_tire.jpg` from the course page. The script finds them automatically in the current folder.

## Method
| Step | What the code does | Why |
|---|---|---|
| 1. Read & resize | Longest side → 800 px | Same scale for both images, so the area limits fit |
| 2. Grayscale | `rgb2gray`, `im2double` | Studs are detected by brightness, colour is not needed |
| 3. Tire mask | Otsu threshold (`graythresh`), dark pixels = tire, keep the **largest** component (`bwareafilt`), `imfill` holes, `imclose` | The tire is much darker than the white background. Filling holes includes the rim/reflections. Eroding by 8 px ignores the bright outline of the tire |
| 4. Candidates | Light Gaussian blur (σ = 0.8), **white top-hat** (disk r = 6), threshold = mean + 3·std of the top-hat inside the tire | The top-hat keeps only bright spots **smaller than the disk** (stud heads) and removes slow brightness changes and large reflections. The adaptive threshold adjusts to each photo's lighting |
| 5. Components | `bwconncomp`, `regionprops` (Area, Perimeter, Eccentricity) | Every candidate becomes one object with measurable shape |
| 6. Filter | Area 4–120 px, circularity 4πA/P² ≥ 0.6, eccentricity ≤ 0.85 | Studs are small and round. Long thin highlights on the tread edges are rejected |
| 7. Decision | Density = studs per 10 000 tire pixels; **> 1.0 → STUDDED** | Using density instead of a raw count makes the rule independent of the image size and how much of the tire is visible |
| 8. Output | Input, tire mask, candidates, final detections outlined (`visboundaries`) | Saved as `result_studded_tire.png` and `result_summer_tire.png` |

## Results
Results figures: `result_studded_tire.png`, `result_summer_tire.png` (produced by running the script).

<!-- After running: add the Command Window table here (tire area, candidates, studs, density, decision) and 1–2 sentences on whether the red outlines are on the real studs. -->

## Limitations
- Fixed size/shape limits only work for photos taken at a similar distance and resolution.
- Bright reflections or wet spots on the tread can look like studs. Worn or dirty studs can look dark and be missed.
- A simple density threshold can fail for partly visible tires. A more robust version could look for the regular **pattern** of studs (they are placed in rows), or use a trained classifier (as in Lab 11).

## AI usage
I used Claude (Anthropic) to complete the teacher's skeleton (tire mask, top-hat candidate detection, shape filtering and the density-based decision) and to write this description.
