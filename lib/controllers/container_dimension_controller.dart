import 'package:flutter/foundation.dart';

class ContainerDimensionController extends ChangeNotifier {
  double _radius = 50.0;

  double get radius => _radius;

  void updateRadius(double newRadius) {
    if (newRadius >= 10 && newRadius <= 200) {
      _radius = newRadius;
      notifyListeners();
    }
  }
}