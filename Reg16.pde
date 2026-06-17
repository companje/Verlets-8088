class Reg16 {
  int value;
  String name;
  int mask = 0xffff;
  int sign = 0x8000;

  Reg16(String name) {
    this.name = name;
  }

  void set(int v) {
    value = v & mask;
  }

  void mov(int v) {
    set(v);
  }

  void mov(Reg16 r) {
    set(r.get());
  }

  void add(int v) {
    set(get() + v);
  }

  void add(Reg16 r) {
    add(r.get());
  }

  void sub(int v) {
    set(get() - v);
  }

  void sub(Reg16 r) {
    sub(r.get());
  }

  void and(int v) {
    set(get() & v);
  }

  void xor(int v) {
    set(get() ^ v);
  }

  void div(int v) {
    if (v == 0) throw new Error("DIV by zero");
    set(get() / v);
  }

  void mul(int v) {
    set(get() * v);
  }

  void shl(int v) {
    if (v > 1) throw new Error("SHL needs CL or 1");
    set(get() << v);
  }

  void shr(int v) {
    if (v > 1) throw new Error("SHR needs CL or 1");
    set(get() >>> v);
  }

  int get() {
    return value & mask;
  }

  int signed() {
    int v = get();
    if ((v & sign) != 0) {
      return v | ~mask;
    }
    return v;
  }
}
