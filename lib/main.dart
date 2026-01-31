import 'package:flutter/material.dart';
import 'flying_icon.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    //key for the source widget where the animation will start from
    final GlobalKey sourceKey = GlobalKey();
    return Scaffold(
      appBar: AppBar(title: const Text('Flying Icon Animation')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                key: FlyingIconAnimationHelper
                    .iconKey, //key for the icon widget (final position)
                onTap: () {
                  FlyingIconAnimationHelper.animateToCart(
                    FlyingIconModel(
                      context: context,
                      sourceKey: sourceKey,
                      icon: const Icon(Icons.shopping_cart),
                      iconColor: Colors.red,
                      duration: 1500, //duration of the animation
                      reverse: true, // as it is already at the final position
                    ),
                  );
                },
                child: Icon(Icons.shopping_cart, size: 50),
              ),
            ],
          ),
          Spacer(),
          ElevatedButton(
            key: sourceKey, //key for the source widget (initial position)
            onPressed: () {
              FlyingIconAnimationHelper.animateToCart(
                FlyingIconModel(
                  context: context,
                  sourceKey: sourceKey,
                  icon: const Icon(Icons.shopping_cart),
                  iconColor: Colors.blue,
                  duration: 1500, //duration of the animation
                ),
              );
            },
            child: const Text('Animate to Cart'),
          ),
          Spacer(),
        ],
      ),
    );
  }
}
