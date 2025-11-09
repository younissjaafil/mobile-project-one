import 'package:flutter/material.dart';
import 'inputfieldwidgets.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String _text = '';
  double _x = -1, _y = -1, _z = -1;

  String image = 'assets/batman.png';

  List<String> images = [
    'assets/batman.png',
    'assets/dog.jpg',
    'assets/spongbob.jpg',
    'assets/superman.png',
  ];

  static int count = 0;

  void updateText() {
    setState(() {
      if (_x == -1 || _y == -1) {
        _text = 'Please fill all fields';
      } else {
        _text = (_x + _y + _z).toString();
      }

      image = images[count];
      count = (count + 1) % images.length;
    });
  }

  void updateTextMultiplication() {
    setState(() {
      if (_x == -1 || _y == -1) {
        _text = 'Please fill all fields';
      } else {
        _text = (_x * _y * _z).toString();
      }
      image = images[count];
      count = (count + 1) % images.length;
    });
  }

  void updateX(String x) {
    if (x.trim() == '') {
      _x = -1;
    } else {
      _x = double.parse(x);
    }
  }

  void updateY(String y) {
    if (y.trim() == '') {
      _y = -1;
    } else {
      _y = double.parse(y);
    }
  }

  void updateZ(String z) {
    if (z.trim() == '') {
      _z = -1;
    } else {
      _z = double.parse(z);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 20.0),
            Text('Result: $_text', style: const TextStyle(fontSize: 18.0)),
            const SizedBox(height: 20.0),
            MyTextField(f: updateX, hint: 'Enter X'),
            const SizedBox(height: 20.0),
            MyTextField(f: updateY, hint: 'Enter Y'),
            const SizedBox(height: 20.0),
            MyTextField(f: updateZ, hint: 'Enter Z'),
            const SizedBox(height: 20.0),
            ElevatedButton(
              onPressed: () {
                updateText();
              },
              child: Text('SUM', style: TextStyle(fontSize: 24.0)),
            ),
            Image.asset(image, width: 250.0, height: 250.0),
            const SizedBox(height: 20.0),
            ElevatedButton(
              onPressed: () {
                updateTextMultiplication();
              },
              child: Text('MULTIPLY', style: TextStyle(fontSize: 24.0)),
            ),
            Image.asset(image, width: 250.0, height: 250.0),
          ],
        ),
      ),
    );
  }
}
