# COMP3419 – Assignment 1b  
### 3D Interactive Scene: Textured Bouncing Balls with Physics Simulation  

**Student ID:** SID530297628
**File:** `SID530297628_Assignment1b.pde`  

---

## Overview
This project is my implementation of a 3D physics simulation of textured balls inside a transparent box. Each ball moves under gravity, bounces off walls and other balls with realistic elasticity, spins and rolls naturally, and eventually comes to rest due to friction and energy loss. You can click anywhere in the window to shoot new textured balls into the scene.

---

## Features
- **Full 3D motion** using Processing’s `P3D` renderer  
- **Realistic physical behavior** including:
  - Gravity and air resistance  
  - Elastic wall and ball collisions  
  - Rolling dynamics with angular velocity
  - Friction for realistic deceleration  
  - “Sleep” detection so balls rest naturally  
- **Interactive shooting system** triggered by mouse clicks  
- **Dynamic textures** loaded from the `/data` folder  
- **Automatic texture resizing** for performance optimization (in case texture files are too large) 

---

## Controls
| Action | Description |
|--------|--------------|
| **Mouse click** | Launch a new textured ball from the front wall |
| **ESC** | Quit the simulation |

---

## Physics Summary
| Property | Description |
|-----------|-------------|
| **Gravity** | Constant downward acceleration (`0, 0.25, 0`) |
| **Wall Restitution** | 0.86: moderately bouncy walls |
| **Ball Restitution** | 0.93: energetic inter ball collisions |
| **Air Resistance** | 0.998: gentle damping in midair |
| **Angular Air Damping** | 0.995: reduces spin gradually in flight |
| **Ground Friction (Linear)** | 0.985: smooth rolling without sudden stops |
| **Ground Friction (Angular)** | 0.993: slower spin loss when rolling |
| **Rolling Resistance** | 0.020: small horizontal deceleration on floor |
| **Sleep Thresholds** | Velocity and spin thresholds ensure stable resting |

---

## Textures
You can add texture images by placing them inside the project’s `/data`folder.

**Supported file formats:**
- `.jpg`
- `.jpeg`
- `.png`

**Performance Tip:**  
High-resolution textures (like 4K) can slow the program. Each texture is automatically resized to 512×512 on load for better performance. This provides smooth rendering without lowering graphics quality.  For best results, use 6–8 medium-sized images (512–1024 px).

---

## Project Structure

SID530297628_Assignment1b
┣ SID530297628_Assignment1b.pde
┗ data/
┣ texture1.jpg
┣ texture2.png
┗ ...



---

## Running the Program
1. Open the `SID530297628_Assignment1b.pde` file in the **Processing IDE**.  
2. Make sure your **data/** folder contains texture images.  
3. Click **Run** (or press `Ctrl + R`) to start the simulation.  
4. Click inside the window to shoot balls into the scene.

---

## Technical Details
- **Environment:** Processing 4 (P3D renderer)  
- **Antialiasing:** `smooth(8)`  
- **Lighting:** Combination of ambient and directional lighting  
- **Physics Model:** Euler integration with friction, restitution, and spin alignment  
- **Performance Optimizations:**
  - Textures resized at load (`im.resize(512, 512)`)  
  - Minimal per frame allocations  
  - Sleep system skips physics for resting balls  
  - Simple pairwise collision loop (efficient for small ball counts)

---

## References

- ChatGPT 5 for markdown formatting & grammar, and minor bug fixes: OpenAI. (2025, August). Introducing GPT-5. https://openai.com/index/introducing-gpt-5/
- Unsplash for all texture files: Unsplash. (n.d.). Guideline: Attribution [Web page]. https://help.unsplash.com/en/articles/2511315-guideline-attribution 

All physics, lighting, and texture handling were implemented by me.

---
