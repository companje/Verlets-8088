final int POINTS = 28;
final int REST = 16;
final int GRAVITY = 1;
final int ITERATIONS = 8;
final int COLS=80;
final int ROWS=50;
final int mem[] = new int[1024*1024*2];
final int R=0xf0000, G=0x0C000, B=0xf4000;
final int channels[] = {R, G, B};
Reg16 ax = new Reg16("ax");
Reg16 bx = new Reg16("bx");
Reg16 cx = new Reg16("cx");
Reg16 dx = new Reg16("dx");
Reg16 si = new Reg16("si");
Reg16 di = new Reg16("di");
Reg16 bp = new Reg16("bp");
Reg16 t1 = new Reg16("t1");
Reg16 t2 = new Reg16("t2");
Reg16 t3 = new Reg16("t3");
Reg16 t4 = new Reg16("t4");
int pointChannel;

Reg16[] x = new Reg16[POINTS];
Reg16[] y = new Reg16[POINTS];
Reg16[] oldX = new Reg16[POINTS];
Reg16[] oldY = new Reg16[POINTS];

PImage img;
PGraphics pg;

void setup() {
  size(640, 480);
  pixelDensity(2);

  img = createImage(COLS*8, 200, RGB);
  pg = createGraphics(COLS, ROWS);

  int startX = width / 2 - ((POINTS - 1) * REST) / 2;
  int startY = 80;

  for (int i = 0; i < POINTS; i++) {
    x[i] = new Reg16("x" + i);
    y[i] = new Reg16("y" + i);
    oldX[i] = new Reg16("ox" + i);
    oldY[i] = new Reg16("oy" + i);

    x[i].mov(startX + i * REST);
    y[i].mov(startY);
    oldX[i].mov(x[i]);
    oldY[i].mov(y[i]);
  }
}

void draw() {
  background(28);
  clearAll();

  verletStep();

  for (int i = 0; i < ITERATIONS; i++) {
    pinEnds();
    solveLinks();
    keepInsideScreen();
  }

  pinEnds();
  drawChain();

  //setCell(25,25,255,R);

  setImageFromMemory(img);
  image(img, 0, 0, width, height);
}

void verletStep() {
  for (int i = 1; i < POINTS - 1; i++) {
    ax.mov(x[i]);
    bx.mov(oldX[i]);
    ax.sub(bx);
    cx.mov(y[i]);
    dx.mov(oldY[i]);
    cx.sub(dx);

    oldX[i].mov(x[i]);
    oldY[i].mov(y[i]);

    x[i].add(ax);
    y[i].add(cx);
    y[i].add(GRAVITY);
  }
}

void pinEnds() {
  x[0].mov(mouseX);
  y[0].mov(mouseY);
  oldX[0].mov(x[0]);
  oldY[0].mov(y[0]);
}

void solveLinks() {
  for (int i = 0; i < POINTS - 1; i++) {
    int j = i + 1;
    ax.mov(x[j]);
    bx.mov(x[i]);
    ax.sub(bx);
    cx.mov(y[j]);
    dx.mov(y[i]);
    cx.sub(dx);
    int dxv = ax.signed();
    int dyv = cx.signed();
    int distance = isqrt((long)dxv * dxv + (long)dyv * dyv);

    if (distance == 0) {
      continue;
    }

    int error = distance - REST;
    int moveX = (int)((long)error * dxv / distance);
    int moveY = (int)((long)error * dyv / distance);

    if (i == 0) {
      x[j].sub(moveX);
      y[j].sub(moveY);
    } else {
      x[i].add(moveX / 2);
      y[i].add(moveY / 2);
      x[j].sub(moveX - moveX / 2);
      y[j].sub(moveY - moveY / 2);
    }
  }
}

void keepInsideScreen() {
  for (int i = 1; i < POINTS - 1; i++) {
    if (x[i].signed() < 0) {
      x[i].mov(0);
    } else if (x[i].signed() > width - 1) {
      x[i].mov(width - 1);
    }

    if (y[i].signed() < 0) {
      y[i].mov(0);
    } else if (y[i].signed() > height - 1) {
      y[i].mov(height - 1);
    }
  }
}

void drawChain() {
  bp.mov(0);
  while (bp.signed() < POINTS) {
    loadPointCell(bp.signed());
    loadPointStyle(bp.signed());
    setCell(si.signed(), di.signed(), t3.signed(), pointChannel);

    if (bp.signed() < POINTS - 1) {
      loadNextPointCell(bp.signed() + 1);
      drawSpan();
    }

    bp.add(1);
  }
}

void loadPointCell(int index) {
  si.mov(y[index].signed());
  si.mov(si.signed() * ROWS / height);
  di.mov(x[index].signed());
  di.mov(di.signed() * COLS / width);
}

void loadNextPointCell(int index) {
  ax.mov(y[index].signed());
  ax.mov(ax.signed() * ROWS / height);
  bx.mov(x[index].signed());
  bx.mov(bx.signed() * COLS / width);
}

void loadPointStyle(int index) {
  t1.mov(index);
  t1.mul(255);
  t1.div(POINTS);
  t1.mov(255 - t1.signed());
  t3.mov(t1);

  t2.mov(R);
  pointChannel = R;
  if (index != 0 && index != POINTS - 1) {
    t2.mov(G);
    pointChannel = G;
  }
  t4.mov(t2);
}

void drawSpan() {
  cx.mov(max(abs(ax.signed() - si.signed()), abs(bx.signed() - di.signed())));
  dx.mov(1);

  while (dx.signed() < cx.signed()) {
    t1.mov(ax.signed() - si.signed());
    t1.mul(dx.signed());
    t1.div(cx.signed());
    t1.add(si);

    t2.mov(bx.signed() - di.signed());
    t2.mul(dx.signed());
    t2.div(cx.signed());
    t2.add(di);

    setCell(t1.signed(), t2.signed(), t3.signed(), pointChannel);
    dx.add(1);
  }
}
