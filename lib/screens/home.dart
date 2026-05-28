import 'package:flutter/material.dart';

import 'login.dart';

class HomeScreen extends StatelessWidget {

  final String username;

  const HomeScreen({
    super.key,
    required this.username,
  });

  final List<Map<String, String>> carList = const [

    {
      "image":
      "https://images.unsplash.com/photo-1503376780353-7e6692767b70",

      "desc":
      "Luxury car with premium interior and smooth performance."
    },

    {
      "image":
      "https://images.unsplash.com/photo-1492144534655-ae79c964c9d7",

      "desc":
      "Sport car designed for speed and high performance driving."
    },

    {
      "image":
      "https://images.unsplash.com/photo-1511919884226-fd3cad34687c",

      "desc":
      "Modern SUV built for comfort and long family trips."
    },

    {
      "image":
      "https://images.unsplash.com/photo-1549924231-f129b911e442",

      "desc":
      "Elegant car with advanced safety and smart features."
    },
  ];

  void showLogoutDialog(BuildContext context) {

    showDialog(

      context: context,

      builder: (context) {

        return AlertDialog(

          title: const Text("Logout"),

          content: const Text(
            "Are you sure want to logout?",
          ),

          actions: [

            ElevatedButton(

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),

              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text("Cancel"),
            ),

            TextButton(

              onPressed: () {

                Navigator.pushAndRemoveUntil(
                  context,

                  MaterialPageRoute(
                    builder: (context) =>
                    const LoginScreen(),
                  ),

                      (route) => false,
                );
              },

              child: const Text(
                "Yes",
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text("Home"),

        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,

        actions: [

          IconButton(

            onPressed: () {
              showLogoutDialog(context);
            },

            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: ListView(

        padding: const EdgeInsets.all(12),

        children: [

          Text(
            "Welcome $username",

            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          ...carList.map(
                (item) {

              return Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Container(

                    height: 180,

                    margin:
                    const EdgeInsets.only(bottom: 8),

                    decoration: BoxDecoration(

                      borderRadius:
                      BorderRadius.circular(15),

                      image: DecorationImage(
                        image:
                        NetworkImage(item['image']!),

                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  Text(
                    item['desc']!,

                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              );
            },
          ).toList(),
        ],
      ),
    );
  }
}