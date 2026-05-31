import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl_phone_field/intl_phone_field.dart'; // Imported International Phone Field
import 'multiple_image_screen.dart';

class CrudScreen extends StatefulWidget {
  const CrudScreen({super.key});

  @override
  State<CrudScreen> createState() => _CrudScreenState();
}

class _CrudScreenState extends State<CrudScreen> {
  late Box box;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String completePhoneNumber = ""; // Stores the merged country code + phone number
  String? imagePath;
  int? editingKey;

  @override
  void initState() {
    super.initState();
    box = Hive.box('carsBox');
  }

  @override
  void dispose() {
    nameController.dispose();
    descController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void clearFields() {
    nameController.clear();
    descController.clear();
    phoneController.clear();
    completePhoneNumber = "";
    imagePath = null;
    editingKey = null;
  }

  Future<void> makeCall(String phoneNumber) async {
    final Uri url = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      showErrorMsg("Could not launch dialer");
    }
  }

  Future<void> sendSMS(String phoneNumber) async {
    final Uri url = Uri(scheme: 'sms', path: phoneNumber);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      showErrorMsg("Could not launch message app");
    }
  }

  Future<void> openWhatsApp(String phoneNumber) async {
    // Strips away characters like '+' or '-' so WhatsApp's URL parsing works perfectly
    String cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    final Uri url = Uri.parse("https://wa.me/$cleanPhone");

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      showErrorMsg("Could not open WhatsApp app");
    }
  }

  void showErrorMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  Future<void> pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      setState(() {
        imagePath = pickedFile.path;
      });
    }
  }

  void showImagePickerOptions(Function setStateDialog) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Choose Image Source",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: Colors.orange),
                  title: const Text("Camera"),
                  onTap: () async {
                    Navigator.pop(context);
                    await pickImage(ImageSource.camera);
                    setStateDialog(() {});
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library, color: Colors.blue),
                  title: const Text("Gallery"),
                  onTap: () async {
                    Navigator.pop(context);
                    await pickImage(ImageSource.gallery);
                    setStateDialog(() {});
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void openDialog({bool isEdit = false}) {
    // Break up full phone number for editing if it exists
    String initialCountryCode = 'IN'; // Default dropdown placeholder
    if (isEdit && completePhoneNumber.isNotEmpty) {
      // Small safety filter to split local digits from full numbers
      if (completePhoneNumber.startsWith('+91')) {
        initialCountryCode = 'IN';
        phoneController.text = completePhoneNumber.replaceFirst('+91', '');
      }
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(isEdit ? "Edit Car" : "Add Car"),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      clearFields();
                    },
                    child: const Icon(Icons.close),
                  )
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () {
                        showImagePickerOptions(setStateDialog);
                      },
                      child: Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: imagePath == null
                            ? const Center(child: Text("Tap to add image"))
                            : Image.file(File(imagePath!), fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: "Car Name",
                        prefixIcon: Icon(Icons.directions_car),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: "Car Description",
                        prefixIcon: Icon(Icons.description),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // NEW INT'L PHONE DESIGN WITH FLAG & COUNTRY CODE PICKER
                    IntlPhoneField(
                      controller: phoneController,
                      initialCountryCode: initialCountryCode,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (phone) {
                        completePhoneNumber = phone.completeNumber; // Automatically bundles code + body digits
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    clearFields();
                  },
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty ||
                        descController.text.trim().isEmpty ||
                        phoneController.text.trim().isEmpty ||
                        imagePath == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please fill all fields + image"),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    Map<String, dynamic> carData = {
                      "name": nameController.text.trim(),
                      "desc": descController.text.trim(),
                      "phone": completePhoneNumber, // Saves global layout string safely
                      "image": imagePath,
                    };

                    if (isEdit && editingKey != null) {
                      await box.put(editingKey, carData);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Updated successfully"),
                          backgroundColor: Colors.blue,
                        ),
                      );
                    } else {
                      await box.add(carData);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Saved successfully"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }

                    Navigator.pop(context);
                    clearFields();
                    setState(() {});
                  },
                  child: Text(isEdit ? "Update" : "Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void editCar(int key, Map data) {
    editingKey = key;
    nameController.text = data["name"];
    descController.text = data["desc"];
    completePhoneNumber = data["phone"] ?? "";
    imagePath = data["image"];
    openDialog(isEdit: true);
  }

  void deleteCar(int key) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning, color: Colors.red),
              SizedBox(width: 10),
              Text("Delete Car"),
            ],
          ),
          content: const Text("Are you sure you want to delete this car?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("No"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await box.delete(key);
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Deleted successfully"),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              child: const Text("Yes"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cars = box.toMap();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Car CRUD"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MultipleImageScreen(),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: () {
          clearFields();
          openDialog();
        },
        child: const Icon(Icons.add),
      ),
      body: cars.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/car_empty.json',
              height: 200,
              width: 200,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 20),
            const Text(
              "No Cars Added Yet",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Tap + button to add your first car",
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: cars.length,
        itemBuilder: (context, index) {
          final key = cars.keys.elementAt(index);
          final data = cars[key];
          final String targetPhone = data["phone"] ?? "";

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: data["image"] != null
                  ? Image.file(
                File(data["image"]),
                width: 50,
                fit: BoxFit.cover,
              )
                  : const Icon(Icons.directions_car),
              title: Text(data["name"]),
              subtitle: Text(data["desc"]),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => editCar(key, data),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deleteCar(key),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) {
                      if (targetPhone.isEmpty) {
                        showErrorMsg("No phone number recorded for this item.");
                        return;
                      }
                      switch (value) {
                        case 'message':
                          sendSMS(targetPhone);
                          break;
                        case 'call':
                          makeCall(targetPhone);
                          break;
                        case 'whatsapp':
                          openWhatsApp(targetPhone);
                          break;
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      const PopupMenuItem(
                        value: 'message',
                        child: Row(
                          children: [
                            Icon(Icons.message, color: Colors.blue),
                            SizedBox(width: 10),
                            Text('Message'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'call',
                        child: Row(
                          children: [
                            Icon(Icons.call, color: Colors.green),
                            SizedBox(width: 10),
                            Text('Call'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'whatsapp',
                        child: Row(
                          children: [
                            Icon(Icons.chat, color: Colors.teal),
                            SizedBox(width: 10),
                            Text('WhatsApp'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}