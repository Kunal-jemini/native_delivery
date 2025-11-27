import 'dart:io';
import 'package:image/image.dart' as img;

Future<String> compressImage(String imagePath) async {
  // Load the image from the file
  final imageFile = File(imagePath);
  final imageBytes = await imageFile.readAsBytes();

  // Decode the image to manipulate it
  img.Image? originalImage = img.decodeImage(imageBytes);

  // Resize the image to a smaller width (e.g., 400px) for lower quality
  img.Image resizedImage =
      img.copyResize(originalImage!, width: 400); // Resize to a width of 400px

  // Encode the image back to a file in JPEG format with low quality
  final compressedBytes =
      img.encodeJpg(resizedImage, quality: 50); // Set quality to 50 (0-100)

  // Create a new file to save the compressed image
  final compressedImageFile = await imageFile.writeAsBytes(compressedBytes);

  return compressedImageFile.path; // Return the path of the compressed image
}
