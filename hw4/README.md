# AE 520 Homework 4

Open the project-root `main.tex` in Overleaf. It imports `hw4/hw4.tex`, which reads one file for each problem from `solutions/`. The course lecture references appear beside the calculations in LaTeX comments. The submission includes the three requested wave and pressure diagrams and an acknowledgment of AI assistance.

| Problem | Main course material | Result checked |
| --- | --- | --- |
| 1. Traveling shock | Lecture 15, with Lectures 3, 7, and 9 for stagnation properties and normal shocks | The computed downstream laboratory velocity is 534.000 m/s. |
| 2. Centered expansion and wall reflection | Lectures 16–18, with Lecture 15 for the moving shock | The wall-reflected characteristics give a tail arrival of 9.980 ms. |
| 3. Continuous compression and wave coalescence | Lectures 19–21 | The matched streams turn to 20.49523° at a common pressure of 5.37937 times the upstream pressure. |
| 4. Oblique-shock reflection | Lectures 19–20, with Lecture 9 for normal-shock relations | The two limiting turning angles are 20.8542° and 25.6067°. |

Run `python hw4/python/check_hw4.py` from the project root to reproduce the numerical checks with the Python standard library.

Run the three scripts in `hw4/matlab/` to regenerate the figures. Each script computes the plotted curves and uses MATLAB's `exportgraphics` to write a vector PDF in `hw4/figures/`. The submission PDF in `preview/` embeds these exports on pages 3, 5, and 7. Overleaf can typeset the editable project using the same three PDFs and the supplied homework class. This class comes from [simurgh9/hw](https://github.com/simurgh9/hw). Its license is in [COPYING](COPYING).
