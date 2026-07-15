import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:online_storage_app/firebase_options.dart';
import 'package:online_storage_app/services/auth_services.dart';
import 'package:online_storage_app/views/home.dart';
import 'package:online_storage_app/views/login.dart';
import 'package:online_storage_app/views/signup.dart';
import 'package:online_storage_app/views/upload_area.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await dotenv.load(fileName: ".env");
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Online Drive',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      routes: {
        "/" : (context) => CheckUser(),
        "/home" : (context) => HomePage(),
        "/login" : (context) => LoginPage(),
        "/signup" : (context) => SignupPage(),
        "/upload" : (context) => UploadArea(),
        },
    );
  }
}
class CheckUser extends StatefulWidget {
  const CheckUser({super.key});

  @override
  State<CheckUser> createState() => _CheckUserState();
}

class _CheckUserState extends State<CheckUser> {
  @override

  @override
  void initState() {
    AuthServices().isLoggerdIn().then(
        (value){
          if(value){
            Navigator.pushReplacementNamed(context, "/home");
          }else{
            Navigator.pushReplacementNamed(context, "/login");
          }
        }
    );
    super.initState();
  }

  Widget build(BuildContext context) {
    return Scaffold();
  }
}

