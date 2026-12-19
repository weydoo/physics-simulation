 // SID530297628_Assignment1b.pde

final float BOX_W = 700;
final float BOX_H = 500;
final float BOX_D = 1200;
final float NEAR_WALL = 0;
final float FAR_WALL  = -BOX_D;
final PVector GRAVITY = new PVector(0, 0.25, 0); 


final float RESTITUTION_WALL = 0.86;
final float RESTITUTION_BALL = 0.93;
final float AIR_RESIST       = 0.998;
final float ANGULAR_AIR      = 0.995;
final float GROUND_FRIC_LIN  = 0.985;  
final float GROUND_FRIC_ANG  = 0.993;  


final float WALL_TANGENT_FRICTION = 0.80;  
final float WALL_SPIN_DAMP        = 0.90;
final float ROLL_RESIST_A         = 0.020; 


final float SLEEP_V_HORIZ    = 0.010;
final float SLEEP_V_VERT     = 0.020;
final int   SLEEP_FRAMES     = 22;


final float MIN_Z_SPEED = 8.0;
final float MAX_Z_SPEED = 16.0;
final float XY_SPREAD   = 6.0;
final float BALL_RADIUS = 32;

ArrayList<Ball> balls;
ArrayList<PImage> textures;

void setup() {
  size(1000, 700, P3D);
  smooth(8);
  textureMode(NORMAL);
  noStroke();
  lights();

  balls = new ArrayList<Ball>();
  textures = loadAllTexturesFromData();
  if (textures.size() < 3)
    println("Need at least 3 textures in data/. Found: " + textures.size());
}

void draw() {
  background(10);
  directionalLight(255, 255, 255, -0.3, -0.4, -1);
  ambientLight(80, 80, 80);

  pushMatrix();
  translate(width/2, height/2, BOX_D * 0.25);
  drawBox();

  for (Ball b : balls) {
    b.applyGravity(GRAVITY);
    b.update();
    b.handleWallCollisions();
  }

  for (int i = 0; i < balls.size(); i++) {
    for (int j = i + 1; j < balls.size(); j++) {
      collide(balls.get(i), balls.get(j));
    }
  }

  for (Ball b : balls) b.display();
  popMatrix();

  fill(255);
  text("Balls: " + balls.size(), 12, 18);
}

void mousePressed() {
  float localX = mouseX - width/2;
  float localY = mouseY - height/2;
  localX = constrain(localX, -BOX_W/2 + BALL_RADIUS, BOX_W/2 - BALL_RADIUS);
  localY = constrain(localY, -BOX_H/2 + BALL_RADIUS, BOX_H/2 - BALL_RADIUS);

  PVector v = new PVector(random(-XY_SPREAD, XY_SPREAD),
                          random(-XY_SPREAD, XY_SPREAD),
                          random(-MAX_Z_SPEED, -MIN_Z_SPEED));

  PImage tex = textures.size() > 0 ? textures.get((int)random(textures.size())) : null;
  balls.add(new Ball(new PVector(localX, localY, NEAR_WALL - BALL_RADIUS - 1), v, tex, BALL_RADIUS));
}

void collide(Ball a, Ball b) {
  PVector delta = PVector.sub(b.pos, a.pos);
  float dist = delta.mag();
  float minDist = a.radius + b.radius;
  if (dist == 0) { delta = new PVector(1, 0, 0); dist = 1; }

  if (dist < minDist) {
    PVector n = delta.copy().div(dist);
    float overlap = minDist - dist;

    a.pos.add(PVector.mult(n, -overlap * 0.5));
    b.pos.add(PVector.mult(n,  overlap * 0.5));

    PVector relVel = PVector.sub(b.vel, a.vel);
    float velAlongNormal = relVel.dot(n);
    if (velAlongNormal > 0) return;

    float j = -(1 + RESTITUTION_BALL) * velAlongNormal / 2.0;
    PVector impulse = PVector.mult(n, j);
    a.vel.sub(impulse);
    b.vel.add(impulse);

    a.onImpactRealignSpin();
    b.onImpactRealignSpin();
  }
}

ArrayList<PImage> loadAllTexturesFromData() {
  ArrayList<PImage> imgs = new ArrayList<PImage>();
  java.io.File dataDir = new java.io.File(dataPath(""));
  if (!dataDir.exists()) return imgs;
  String[] allowed = { ".jpg", ".jpeg", ".png" };
  java.io.File[] files = dataDir.listFiles();
  if (files != null) {
    for (java.io.File f : files) {
      String name = f.getName().toLowerCase();
      for (String ext : allowed) {
        if (name.endsWith(ext)) {
          PImage im = loadImage(f.getName());
          if (im != null) {
            im.resize(512, 512);
            imgs.add(im);
          }
          break;
        }
      }
    }
  }
  return imgs;
}


PVector reflectWithFriction(PVector v, PVector n, float restitution, float tangentFriction) {
  float vn = v.dot(n);
  PVector v_n = n.copy().mult(vn);
  PVector v_t = PVector.sub(v, v_n);

  PVector v_n_after = n.copy().mult(-restitution * vn);
  PVector v_t_after = v_t.mult(tangentFriction);
  return v_t_after.add(v_n_after);
}

void applyRollingResistance(Ball b) {
  PVector vH = new PVector(b.vel.x, 0, b.vel.z);
  float speed = vH.mag();
  if (speed <= 0) return;

  float decel = ROLL_RESIST_A;
  if (speed <= decel) {
    b.vel.x = 0;
    b.vel.z = 0;
  } else {
    PVector drag = vH.normalize().mult(-decel);
    b.vel.add(drag);
  }
}

void drawBox() {
  pushStyle();
  stroke(180, 180, 200);
  noFill();

  float x0 = -BOX_W/2, x1 =  BOX_W/2;
  float y0 = -BOX_H/2, y1 =  BOX_H/2;
  float z0 = FAR_WALL, z1 = NEAR_WALL;

  line(x0,y0,z0, x0,y1,z0);  line(x1,y0,z0, x1,y1,z0);
  line(x0,y0,z1, x0,y1,z1);  line(x1,y0,z1, x1,y1,z1);
  line(x0,y0,z0, x1,y0,z0);  line(x0,y0,z1, x1,y0,z1);
  line(x0,y1,z0, x1,y1,z0);  line(x0,y1,z1, x1,y1,z1);
  line(x0,y0,z0, x0,y0,z1);  line(x1,y0,z0, x1,y0,z1);
  line(x0,y1,z0, x0,y1,z1);  line(x1,y1,z0, x1,y1,z1);

  stroke(255, 40);
  for (int x = ceil(x0/50)*50; x <= x1; x += 50) line(x, y1, z0, x, y1, z1);
  for (int z = (int)z0; z <= z1; z += 50)        line(x0, y1, z, x1, y1, z);
  popStyle();
}

class Ball {
  PVector pos, vel, acc;
  float radius;

  float spinSpeed;
  PVector spinAxis;
  PMatrix3D rot;

  PImage tex;
  PShape s;

  boolean onGround = false;
  int stillFrames = 0;
  boolean sleeping = false;

  Ball(PVector p, PVector v, PImage t, float r) {
    pos = p.copy();
    vel = v.copy();
    acc = new PVector();
    radius = r;

    spinAxis = v.copy().cross(new PVector(0,1,0));
    if (spinAxis.mag() < 1e-6) spinAxis.set(1,0,0);
    spinAxis.normalize();
    spinSpeed = v.mag() * 0.02;

    rot = new PMatrix3D();
    tex = t;
    s = createShape(SPHERE, radius);
    if (tex != null) s.setTexture(tex);
  }

  void applyGravity(PVector g) {
    if (!sleeping) acc.add(g);
  }

  void update() {
    if (sleeping) return;

    vel.add(acc);
    pos.add(PVector.add(vel, PVector.mult(acc, 0.5)));
    acc.set(0, 0, 0);
    vel.mult(AIR_RESIST);

    if (onGround) {
      PVector vH = new PVector(vel.x, 0, vel.z);
      float speedH = vH.mag();

      if (speedH > 0.0001) {
        PVector targetAxis = vH.cross(new PVector(0,1,0));
        if (targetAxis.mag() < 1e-6) targetAxis.set(1,0,0);
        targetAxis.normalize();
        spinAxis.lerp(targetAxis, 0.35);
        spinAxis.normalize();

        float omegaTarget = speedH / radius;
        spinSpeed = lerp(spinSpeed, omegaTarget, 0.60);
      } else spinSpeed *= 0.85;

      spinSpeed *= GROUND_FRIC_ANG;
      vel.x *= GROUND_FRIC_LIN;
      vel.z *= GROUND_FRIC_LIN;
      applyRollingResistance(this);

    } else {
      if (vel.mag() > 0.1) {
        PVector targetAxis = vel.copy().cross(new PVector(0,1,0));
        if (targetAxis.mag() < 1e-6) targetAxis.set(1,0,0);
        targetAxis.normalize();
        spinAxis.lerp(targetAxis, 0.20);
        spinAxis.normalize();
      }
      spinSpeed *= ANGULAR_AIR;
    }

    PVector vH2 = new PVector(vel.x, 0, vel.z);
    if (onGround && vH2.mag() < SLEEP_V_HORIZ && abs(vel.y) < SLEEP_V_VERT && abs(spinSpeed) < (SLEEP_V_HORIZ / radius) * 1.2) {
      stillFrames++;
      if (stillFrames > SLEEP_FRAMES) {
        vel.set(0,0,0);
        spinSpeed = 0;
        sleeping = true;
        return;
      }
    } else stillFrames = 0;

    if (abs(spinSpeed) > 0) applySpin();
  }

  void handleWallCollisions() {
    if (sleeping) return;
    boolean hit = false;
    onGround = false;

    float left = -BOX_W/2 + radius;
    float right =  BOX_W/2 - radius;
    float top = -BOX_H/2 + radius;
    float bottom =  BOX_H/2 - radius;
    float nearZ = NEAR_WALL - radius;
    float farZ  = FAR_WALL + radius;

    if (pos.x < left) {
      pos.x = left;
      vel = reflectWithFriction(vel, new PVector(1,0,0), RESTITUTION_WALL, WALL_TANGENT_FRICTION);
      hit = true;
    }
    if (pos.x > right) {
      pos.x = right;
      vel = reflectWithFriction(vel, new PVector(-1,0,0), RESTITUTION_WALL, WALL_TANGENT_FRICTION);
      hit = true;
    }
    if (pos.y < top) {
      pos.y = top;
      vel = reflectWithFriction(vel, new PVector(0,1,0), RESTITUTION_WALL, WALL_TANGENT_FRICTION);
      hit = true;
    }
    if (pos.y > bottom) {
      pos.y = bottom;
      vel = reflectWithFriction(vel, new PVector(0,-1,0), RESTITUTION_WALL, WALL_TANGENT_FRICTION);
      hit = true;
      onGround = true;
      if (abs(vel.y) < 1) vel.y = 0;
    }
    if (pos.z > nearZ) {
      pos.z = nearZ;
      vel = reflectWithFriction(vel, new PVector(0,0,-1), RESTITUTION_WALL, WALL_TANGENT_FRICTION);
      hit = true;
    }
    if (pos.z < farZ) {
      pos.z = farZ;
      vel = reflectWithFriction(vel, new PVector(0,0,1), RESTITUTION_WALL, WALL_TANGENT_FRICTION);
      hit = true;
    }

    if (hit) {
      spinSpeed *= WALL_SPIN_DAMP;
      onImpactRealignSpin();
    }
  }

  void onImpactRealignSpin() {
    if (sleeping) return;
    PVector vRef = onGround ? new PVector(vel.x, 0, vel.z) : vel.copy();
    if (vRef.mag() < 1e-6) return;

    PVector targetAxis = vRef.cross(new PVector(0,1,0));
    if (targetAxis.mag() < 1e-6) targetAxis.set(1,0,0);
    targetAxis.normalize();
    spinAxis.lerp(targetAxis, 0.6);
    spinAxis.normalize();

    float speedRef = onGround ? vRef.mag() : vel.mag();
    float omegaTarget = (onGround ? speedRef / radius : speedRef * 0.02);
    spinSpeed = max(spinSpeed * 0.9f, omegaTarget * 0.8f);
  }

  void applySpin() {
    float s = sin(spinSpeed / 2.0), c = cos(spinSpeed / 2.0);
    float x = spinAxis.x * s, y = spinAxis.y * s, z = spinAxis.z * s, w = c;
    PMatrix3D qrot = new PMatrix3D(
      1-2*y*y-2*z*z, 2*x*y-2*z*w,   2*x*z+2*y*w,   0,
      2*x*y+2*z*w,   1-2*x*x-2*z*z, 2*y*z-2*x*w,   0,
      2*x*z-2*y*w,   2*y*z+2*x*w,   1-2*x*x-2*y*y, 0,
      0,0,0,1
    );
    rot.apply(qrot);
  }

  void display() {
    pushMatrix();
    translate(pos.x, pos.y, pos.z);
    applyMatrix(rot);
    shape(s);
    popMatrix();
  }
}
