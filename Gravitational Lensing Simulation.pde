import controlP5.*;

ControlP5 cp5;

PImage source;

float thetaE = 80;
float scale = 0.8; 

float lensX, lensY;

float srcX = 0;
float srcY = 0;
boolean draggingSource = false;

void setup() {
  size(800, 600);
  frameRate(60);
  cp5 = new ControlP5(this);
  
  cp5.addSlider("einsteinRadius")
    .setPosition(0, 150)
    .setSize(200, 20)
    .setRange(1, 200)
    .setValue(thetaE)
    .setCaptionLabel("Einstein Radius");


  source = loadImage("galaxy.jpg");

  lensX = width/2;
  lensY = height/2;
}

void draw() {
  loadPixels();
  
  thetaE = cp5.getController("einsteinRadius").getValue();
  
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {

      // Image-plane angle relative to lens center
      float thx = x - lensX;
      float thy = y - lensY;
      
      // SIS deflection
      float r = sqrt(thx*thx + thy*thy);
      if (r < 1) r = 1; // clamp to 1 to prevent division by 0
      float ax = thetaE * thx / r;
      float ay = thetaE * thy / r;

      // Lens equation: beta = theta - alpha
      float bx = thx - ax;
      float by = thy - ay;

      bx += srcX;
      by += srcY;

      // Map to source image coordinates
      float sx = source.width/2 + bx * scale;
      float sy = source.height/2 + by * scale;

      int col = color(0);
      if (sx >= 0 && sx < source.width && sy >= 0 && sy < source.height) {
        col = source.get(int(sx), int(sy));
      }

      pixels[y*width + x] = col;
    }
  }

  updatePixels();
}

void mousePressed() {
  draggingSource = true;
}

void mouseDragged() {
  if (draggingSource) {
    srcX += (mouseX - pmouseX);
    srcY += (mouseY - pmouseY);
  }
}

void mouseReleased() {
  draggingSource = false;
}
