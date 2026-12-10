# Dou Engine - Core

Dou Engine is a small and relatively complex DoD 3D game engine written in C++.
This engine started as a small 2 day personal project and pretty quickly grown into a relatively complex (and still in fact, personal) one. 

This repository contains the core engine library. There is also [Whisk](https://github.com/BlidDev/Whisk), a GUI-based editor for Dou.

> [!NOTE]
> Dou Engine was created for learning and fun. It is not intended for use as a production-ready engine, but you are welcome to use it for any other purpose.

![Example scene](screenshots/demo_scene.png)

## Main Features

### Core

- Scene-based workflow with interchangeable scenes
- ECS powered by EnTT
- Entity hierarchy
- Native C++ and Lua scripting support
- Efficient, cached resource management
- Reading and writing for custom project and scene YAML files

### Rendering

- Camera post-processing support
- Basic but functional lighting calculations
- Layer-based rendering
- Custom model file format

### Physics

- AABB collision system
- Lua- and C++-based intersection behavior
- Basic physics calculations

## Building From Source

Clone the repository and initialize its submodules:

```bash
git clone https://github.com/BlidDev/dou_engine
cd dou_engine
git submodule update --init --recursive
```

Create a build directory and configure the project:

```bash
mkdir build

./utils/generate_[linux/windows].[sh/bat]
```

## Making Your First Project

For an introduction to creating and running a project, see the [First Project guide](engine/include/engine.h).

## Documentation

Documentation is maintained on the [Dou wiki](https://github.com/BlidDev/dou_engine/wiki). If something is missing or unclear, please open an issue so it can be documented.

## Known Bugs and Incomplete Features

### Physics

- Rotations do not affect collision checks. AABB colliders remain aligned with the object's dimensions rather than rotating with it.
- Pushing non-static objects can occasionally produce unexpected behavior, including unwanted velocity increases.
- Extremely high or low values for `mass`, `velocity`, or `gravity` can produce unexpected behavior.
- The AABB system is basic and remains a top development priority.

### Rendering

- The lighting system is functional, but shadows are not implemented yet. As a result, enclosed areas can still be affected by lights outside those areas.

- Layering and rendering of transparent textures isn't implemented yet.

### Other

- Lua support is extensive, but some C++ functions may not yet have Lua bindings. If you encounter a missing binding, please open an issue.

---
Have Fun! :D
