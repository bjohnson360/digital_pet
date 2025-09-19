import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  Timer? _hungerTimer;
  int happinessLevel = 50;
  int hungerLevel = 50;

  // (2) Energy Level Logic
  int energyLevel = 100;
  String? selectedActivity;

  @override
  void initState() {
    super.initState();
    // Hunger increases over time
    _hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      setState(() {
        hungerLevel += 5;
        if (hungerLevel > 100) hungerLevel = 100;

        if (hungerLevel >= 80) {
          happinessLevel -= 5;
          if (happinessLevel < 0) happinessLevel = 0;
        }

        // Energy slowly drains over time
        energyLevel -= 2;
        if (energyLevel < 0) energyLevel = 0;
      });
    });
  }

  void _playWithPet() {
    setState(() {
      happinessLevel += 10;
      if (happinessLevel > 100) happinessLevel = 100;
      _updateHunger();
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel -= 10;
      if (hungerLevel < 0) hungerLevel = 0;
      _updateHappiness();
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }

    if (happinessLevel > 100) happinessLevel = 100;
    if (happinessLevel < 0) happinessLevel = 0;
  }

  void _updateHunger() {
    hungerLevel += 5;
    if (hungerLevel > 100) {
      hungerLevel = 100;
      happinessLevel -= 20;
      if (happinessLevel < 0) happinessLevel = 0;
    }
  }

  // (4) Update Pet State based on chosen activity
  void _performActivity() {
    if (selectedActivity == null) return;

    setState(() {
      switch (selectedActivity) {
        case "Play":
          happinessLevel += 15;
          energyLevel -= 10;
          break;
        case "Sleep":
          energyLevel += 20;
          hungerLevel += 5;
          break;
        case "Walk":
          happinessLevel += 10;
          energyLevel -= 5;
          hungerLevel += 5;
          break;
      }

      // Clamp values
      if (happinessLevel > 100) happinessLevel = 100;
      if (happinessLevel < 0) happinessLevel = 0;
      if (energyLevel > 100) energyLevel = 100;
      if (energyLevel < 0) energyLevel = 0;
      if (hungerLevel > 100) hungerLevel = 100;
      if (hungerLevel < 0) hungerLevel = 0;
    });
  }

  // Mood color based on happiness
  Color _moodColor() {
    if (happinessLevel > 70) return Colors.green;
    if (happinessLevel >= 30) return Colors.yellow;
    return Colors.red;
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Pet outline with mood color
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  _moodColor(),
                  BlendMode.srcIn,
                ),
                child: Image.asset(
                  'assets/cat-outline.png',
                  width: 200,
                  height: 200,
                ),
              ),
              SizedBox(height: 16.0),

              Text(
                'Name: $petName',
                style: TextStyle(fontSize: 20.0),
              ),
              SizedBox(height: 16.0),
              Text(
                'Happiness Level: $happinessLevel',
                style: TextStyle(fontSize: 20.0),
              ),
              SizedBox(height: 16.0),
              Text(
                'Hunger Level: $hungerLevel',
                style: TextStyle(fontSize: 20.0),
              ),
              SizedBox(height: 16.0),

              // (1) Energy Bar Widget
              Text(
                'Energy Level:',
                style: TextStyle(fontSize: 20.0),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: LinearProgressIndicator(
                  value: energyLevel / 100,
                  minHeight: 20,
                  backgroundColor: Colors.grey[300],
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 16.0),

              ElevatedButton(
                onPressed: _playWithPet,
                child: Text('Play with Your Pet'),
              ),
              SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: _feedPet,
                child: Text('Feed Your Pet'),
              ),
              SizedBox(height: 32.0),

              // (3) Activity Selection
              DropdownButton<String>(
                value: selectedActivity,
                hint: Text("Choose an activity"),
                items: <String>["Play", "Sleep", "Walk"]
                    .map((activity) => DropdownMenuItem(
                          value: activity,
                          child: Text(activity),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedActivity = value;
                  });
                },
              ),
              SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: _performActivity,
                child: Text('Do Activity'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
