# Experiment 5

## About this experiment
> [!IMPORTANT]
> Sample code for demonstration only, **not intended for productive use of any kind**. See the
> [repository README](../README.md#about-this-project).

As a DC Operator, I want to be able to visualize connections, relationships or data flow between different assets, that would otherwise be invisible in the real world.
By selecting a server devices’ port, the operator can display the current information about currently attached cable, like
- accessible bandwidth, through the width of the underlying spline
- current utilization in up- and download through the density of the data particles, and
- the up- and download speed through the movement speed of the particles.

This information, displayed in its spatial context, supports the operator to access and comprehend complex information about the data flow in the DC.
<img src="docs/Exp5_Viz_1.png" alt="Server unit selected" width="18%">
<img src="docs/Exp5_Viz_2.png" alt="UI that shows small bandwith" width="21%">
<img src="docs/Exp5_Viz_3.png" alt="UI that shows high bandwith" width="21%">
<img src="docs/Exp5_Viz_4.png" alt="UI that shows a broken connection in red" width="21%">


The Godot project contains a proof of concept where users can import usd stages that contain a basisCurve prim. 
This prim is going to be converted into a UsdPath3D node and an additional node inside the scene is going to bake the 
path data (position and up-vector) into a set of textures. These textures are used to drive a particle system that has its particles 
follow the imported curve.


## The flow

- Open `usd_import.tscn` in the Godot editor
- Click on `IDTXFlow` above the viewport to import an usd stage from the `usd` folder to the scene
- Select the `CurveBaker` node and click on `Bake path3D positions` to create the particle emitter
  
<img src="docs/Exp5_walkthrough.gif" alt="UI that shows a broken connection in red" width="50%">
<img src="docs/Exp5_particles.gif" alt="UI that shows a broken connection in red" width="36%">

## Requirements and Setup
- Windows, Godot 4.7.2
- No external build of IDTX-Flow needed since this experiment ships with a custom version that offers support for usd basisCurves.

## Code Layout
- `scenes/` — Godot scenes (`.tscn`), including the particle demo, the curve position baker, and the USD import setup.
- `scripts/` — curve position baker/debugger and the particle-curve assembler.
- `shaders/` — `follow_curve_simple.gdshader` used to drive particles along a curve.
- `textures/` — baked texture resources (`.tres`) used by the shaders/particles.
- `usd/` — source USD assets imported into the project.

Baked curve data flows from `usd/` → `scripts/curve_position_baker.gd` → `textures/*.tres` → `shaders/follow_curve_simple.gdshader`, which drives the particle system defined in `scenes/particles.tscn`.

## Licensing
[IDTXFlow](https://github.com/Immersive-Data-Center-Management/idtx-flow)
is prebuilt and put into `addons/IDTXFlow/` and comes with its own licenses (see its release, incl.
`LICENSES-THIRD-PARTY/`).
