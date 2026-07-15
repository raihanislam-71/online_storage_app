
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:online_storage_app/services/db_service.dart';
import 'package:permission_handler/permission_handler.dart';


//uploading files to cloudinary
Future<bool> uploadToCloudinary(FilePickerResult? filePickerResult) async {
  if (filePickerResult == null || filePickerResult.files.isEmpty) {
    print("No file selected!");
    return false;
  }

  File file = File(filePickerResult.files.single.path!);
  String cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '';

  //Create a Multipart Request to upload the file
  var uri = Uri.parse("http://api.cloudinary.com/v1_1/$cloudName/raw/upload");
  var request = http.MultipartRequest("POST", uri);

  // Web এর জন্য bytes এবং Mobile/Desktop এর জন্য path ব্যবহার
  if (kIsWeb) {
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        filePickerResult.files.first.bytes!,
        filename: filePickerResult.files.first.name,
      ),
    );
  } else {
    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        filePickerResult.files.first.path!,
        filename: filePickerResult.files.first.name,
      ),
    );
  }

  request.fields["upload_preset"] = 'preset-for-file-upload';
  request.fields["resource-type"] = 'raw';

  //Send the request and await the response
  var response = await request.send();

  //Get the response as text
  var responseBody = await response.stream.bytesToString();

  // Print the response
  print(responseBody);

  if (response.statusCode == 200) {
    var jsonResponse = jsonDecode(responseBody);
    Map<String, String> requiredData = {
      "name": filePickerResult.files.first.name,
      "id": jsonResponse["public_id"],
      "extension": filePickerResult.files.first.extension!,
      "size": jsonResponse["bytes"].toString(),
      "url": jsonResponse["secure_url"],
      "created_at": jsonResponse["created_at"],
    };

    await DbService().saveUploadedFileData(requiredData);

    print("upload successful!");
    return true;
  } else {
    print("Upload failed with status : ${response.statusCode}");
    return false;
  }
}

//delete  specific file from cloudinary
Future<bool> deleteFromCloudinary(String publicId) async {
  //cloudinary details
  String cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '';
  String apiKey = dotenv.env['CLOUDINARY_API_KEY'] ?? '';
  String apiSecret = dotenv.env['CLOUDINARY_API_SECRET'] ?? '';

  //Generate timestamp
  int timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

  //Prepare the string for signature generation
  String toSign = 'public_id=$publicId&timestamp=$timestamp$apiSecret';

  //generate the signature SHA1
  var bytes = utf8.encode(toSign);
  var digest = sha1.convert(bytes);
  String signature = digest.toString();

  //Prepare the request url
  var uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/raw/destroy");

  //Create the request
  var response = await http.post(
    uri,
    body: {
      'public_id': publicId,
      'timestamp': timestamp.toString(),
      'api_key': apiKey,
      'signature': signature,
    },
  );
  if (response.statusCode == 200) {
    var responseBody = jsonDecode(response.body);
    print(responseBody);
    if (responseBody['result'] == 'ok') {
      print("File delete successfully.");
      return true;
    } else {
      print("failed to delete the file.");
      return false;
    }
  } else {
    print(
      "Failed to delete the file, Status: ${response.statusCode} : ${response.reasonPhrase}",
    );
    return false;
  }
}

//download the user file inside the download folder
Future<bool> downloadFileFromCloudinary(String url, String fileName) async {
  try {
    //request storage permission
    var status = await Permission.storage.request();
    var manageStatus = await Permission.manageExternalStorage.request();
    if (status == PermissionStatus.granted &&
        manageStatus == PermissionStatus.granted) {
      //the user has granted both permission, so proceed
      print("Storage permision granted");
    } else {
      //the user has permanently denied one or both permission, so open the settings
      await openAppSettings();
    }
    //Get the download directory
    Directory? downloadsDir = Directory('storage/emulated/0/Download');
    if (!downloadsDir.existsSync()) {
      print("Download directory not found");
      return false;
    }

    //Create the file path
    String filePath = '${downloadsDir.path}/$fileName';

    //make the HTTP get request
    var response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      File file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      print("File downloaded successfully! Saved at : $filePath");
      return true;
    } else {
      print("Failed to download file. Status code : ${response.statusCode}");
      return false;
    }
  } catch (e) {
    print("Error downloading file: $e");
    return false;
  }
}



////sodo mobile are jonno use kora jai

// //uploading files to cloudinary
// import 'dart:io';
// import 'package:http/http.dart' as http;
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';

// Future<bool> uploadToCloudinary(FilePickerResult? filePickerResult) async {
//   if (filePickerResult == null || filePickerResult.files.isEmpty) {
//     print("No file selected!");
//     return false;
//   }

//   File file = File(filePickerResult.files.single.path!);
//   String cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '';

//   //Create a Multipart Request to upload the file
//   var uri = Uri.parse("http://api.cloudinary.com/v1_1/$cloudName/raw/upload");
//   var request = http.MultipartRequest("POST", uri);

//   //Read the file context as bytes
//   var fileBytes = await file.readAsBytes();
//   var multipartFile = http.MultipartFile.fromBytes(
//     'file',
//     fileBytes,
//     filename: file.path.split('/').last,
//   );

//   request.files.add(multipartFile);
//   request.fields["upload_preset"] = 'preset-for-file-upload';
//   request.fields["resource-type"] = 'raw';

//   //Send the request and await the response
//   var response = await request.send();

//   //Get the response as text
//   var responseBody = await response.stream.bytesToString();

//   // Print the response
//   print(responseBody);

//   if(response.statusCode == 200){
//     print("upload successful!");
//     return true;
//   }else{
//     print("Upload failed with status : ${response.statusCode}");
//     return false;
//   }
// }
