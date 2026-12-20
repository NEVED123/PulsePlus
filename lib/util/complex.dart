import "dart:math" as m;

class Complex {
  num r;
  num i;

  Complex({this.r = 0, this.i = 0});

  Complex operator *(Complex other) {
    num real = r * other.r - i * other.i;
    num imaginary = r * other.i + other.r * i;
    return Complex(r: real, i: imaginary);
  }

  Complex operator +(Complex other) {
    return Complex(r: r + other.r, i: i + other.i);
  }

  Complex operator -(Complex other) {
    return Complex(r: r - other.r, i: i - other.i);
  }

  // Complex operator /(Complex other) {
  //   num real =
  //       (this.r * other.r + this.i * other.i) /
  //       (m.pow(other.r, 2) + m.pow(other.i, 2));
  //   num imaginary =
  //       (this.i * other.r - this.r * other.i) /
  //       (m.pow(other.r, 2) + m.pow(other.i, 2));
  //   return Complex(r: real, i: imaginary);
  // }

  static Complex pow(num base, Complex expo) {
    num real = m.pow(base, expo.r) * m.cos(expo.i * m.log(base));
    num imaginary = m.sin(expo.i * m.log(base));
    return Complex(r: real, i: imaginary);
  }

  static double magnitude(Complex n) {
    return m.sqrt(m.pow(n.r, 2) + m.pow(n.i, 2));
  }

  @override
  String toString() {
    String output = '';
    if (r == 0 && i == 0) {
      output += '0';
    }
    if (r != 0) {
      output += r.toString();
    }
    if (i != 0) {
      output += ' + ${i}i';
    }
    return output;
  }
}
