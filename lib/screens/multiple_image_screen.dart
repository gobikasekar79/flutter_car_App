import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class MultipleImageScreen extends StatefulWidget {
  const MultipleImageScreen({super.key});

  @override
  State<MultipleImageScreen> createState() => _MultipleImageScreenState();
}

class _MultipleImageScreenState extends State<MultipleImageScreen>
    with TickerProviderStateMixin {
  final ImagePicker picker = ImagePicker();
  List<File> images = [];

  final PageController pageController = PageController();
  int currentIndex = 0;

  // 1. Explicit Animation Controller for the continuous rotation
  late AnimationController _rotationController;

  // 2. Curved Animation setup (Controller + Curve) for the elastic scaling
  late AnimationController _curvedController;
  late Animation<double> _elasticScaleAnimation;

  @override
  void initState() {
    super.initState();

    // Setup for Animation 3: AnimationController (Continuous Loop)
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // Setup for Animation 2: Curved Animation (Elastic pulse behavior)
    _curvedController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _elasticScaleAnimation = CurvedAnimation(
      parent: _curvedController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    pageController.dispose();
    _rotationController.dispose();
    _curvedController.dispose();
    super.dispose();
  }

  void showMsg(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> pickFromCamera() async {
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        images.add(File(image.path));
      });
      showMsg("Image added successfully", Colors.green);
    }
  }

  Future<void> pickFromGallery() async {
    final List<XFile> pickedImages = await picker.pickMultiImage();
    if (pickedImages.isNotEmpty) {
      setState(() {
        images.addAll(pickedImages.map((e) => File(e.path)));
      });
      showMsg("${pickedImages.length} image(s) added", Colors.green);
    }
  }

  void deleteImage(int index) {
    setState(() {
      images.removeAt(index);
      if (currentIndex >= images.length && currentIndex > 0) {
        currentIndex = images.length - 1;
      }
    });
    showMsg("Image deleted", Colors.red);
  }

  void openBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(15),
          child: Wrap(
            children: [
              const Center(
                child: Text(
                  "Choose Image Source",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.orange),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(context);
                  pickFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.orange),
                title: const Text("Gallery"),
                onTap: () {
                  Navigator.pop(context);
                  pickFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget imageContainer() {
    if (images.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.orange),
        ),
        child: const Center(
          child: Text(
            "No Images Selected",
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ),
      );
    }

    return Stack(
      children: [
        PageView.builder(
          controller: pageController,
          itemCount: images.length,
          onPageChanged: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          itemBuilder: (context, index) {
            return Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.file(
                      images[index],
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.red,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.close, color: Colors.white, size: 18),
                      onPressed: () => deleteImage(index),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        if (currentIndex > 0)
          Positioned(
            left: 10,
            top: 0,
            bottom: 0,
            child: CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              ),
            ),
          ),
        if (currentIndex < images.length - 1)
          Positioned(
            right: 10,
            top: 0,
            bottom: 0,
            child: CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(
                icon: const Icon(Icons.arrow_forward, color: Colors.white),
                onPressed: () {
                  pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              ),
            ),
          ),
        Positioned(
          bottom: 10,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              images.length,
                  (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: currentIndex == index ? 12 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: currentIndex == index ? Colors.orange : Colors.white70,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Multiple Image Picker"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            // TOP HALF - Half of the page layout for Image Slider
            Expanded(
              flex: 11,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: imageContainer(),
                  ),
                  const SizedBox(width: 10),
                  Align(
                    alignment: Alignment.topCenter,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      ),
                      onPressed: openBottomSheet,
                      icon: const Icon(Icons.image),
                      label: const Text("Image"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Text section cleanly below the top container
            Text(
              "Selected Images : ${images.length}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // BOTTOM HALF - Divided into 3 built-in animated containers
            Expanded(
              flex: 12,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // 1. Tween Animation Builder Example
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.96, end: 1.04),
                      duration: const Duration(seconds: 2),
                      curve: Curves.easeInOut,
                      onEnd: () {},
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: child,
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        height: 75,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.waves, color: Colors.blue),
                            SizedBox(width: 12),
                            Text(
                              "1. Tween Animation (Implicit Pulse)",
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 2. Curved Animation Example
                    ScaleTransition(
                      scale: _elasticScaleAnimation,
                      child: Container(
                        width: double.infinity,
                        height: 75,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.gesture, color: Colors.green),
                            SizedBox(width: 12),
                            Text(
                              "2. Curved Animation (Elastic Scale)",
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 3. Explicit Animation Controller Example
                    RotationTransition(
                      turns: _rotationController,
                      child: Container(
                        width: double.infinity,
                        height: 75,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.purple.shade200),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.refresh, color: Colors.purple),
                            SizedBox(width: 12),
                            Text(
                              "3. Animation Controller (Spin)",
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}