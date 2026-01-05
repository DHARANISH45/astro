import 'package:flutter/material.dart';

class SecondScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // removes default back button
        title: Text("Second Page", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      centerTitle: true, ), // 👈 comma here is important

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "This is the Second Page!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // back to previous page
              },
              child: Text("⬅️ Back to Home Page"),
            ),
          ],
        ),
      ),
    );
  }
}
