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


The Godot project contains a sample scene where users can import usd stages that contain a basisCurve prim. 
This prim is going to be converted into a UsdPath3D node and an additional node inside the scene is going to bake the 
path data (position and up-vector) into a set of textures. These textures are used to drive a particle system that has its particles 
follow the imported curve.

<img width="100%" height="100%" alt="Exp5_overview" src="https://github.com/user-attachments/assets/7fc42b01-e8c7-4d14-9911-604f089e812d" /> 

## The flow

