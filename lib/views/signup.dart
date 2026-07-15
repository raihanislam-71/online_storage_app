import 'package:flutter/material.dart';
import 'package:online_storage_app/services/auth_services.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<SignupPage> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: formKey,
        child: Center(
          child: Column(
            children: [
              SizedBox(height: 120,),
              SizedBox(
                width: MediaQuery.of(context).size.width * .9,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Sign Up",style: TextStyle(fontSize: 40,fontWeight: FontWeight.w700),),

                    const Text("Create a new account and ge started"),

                    SizedBox(height: 10,),

                    SizedBox(
                      width: MediaQuery.of(context).size.width * .9,
                      child: TextFormField(
                        validator: (value) => value!.isEmpty ? "Email cannnot be emty." : null,
                        controller: _emailController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          label: Text("Email"),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10,),

                    SizedBox(
                      width: MediaQuery.of(context).size.width * .9,
                      child: TextFormField(
                        validator: (value) => value!.length < 8 ? "password should have atleast 8 characters " : null,
                        controller: _passwordController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          label: Text("Password"),
                        ),
                      ),
                    ),
                    SizedBox(height: 10,),
                    SizedBox(
                      height: 60,
                      width: MediaQuery.of(context).size.width * .9,
                      child: ElevatedButton(
                          onPressed: (){
                            if(formKey.currentState!.validate()){
                              AuthServices().createAccountWithEmail(_emailController.text, _passwordController.text).then((value){
                                if(value == "Account Created"){
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Account Created"))
                                  );
                                  Navigator.restorablePushNamedAndRemoveUntil(
                                    context, "/home", (route) => false,
                                  );
                                }else{
                                  ScaffoldMessenger.of(context).showSnackBar(

                                    SnackBar(
                                      content: Text(
                                        value,
                                        style: const TextStyle(color: Colors.white),
                                      ),
                                      backgroundColor: Colors.red.shade400,
                                    ),
                                  );
                                }
                              });
                            }
                          },
                          child: Text("Sign up",style: TextStyle(fontSize: 16),),
                      ),
                    ),
                    SizedBox(height: 10,),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Already have and account?"),
                        TextButton(onPressed: (){
                          Navigator.pop(context);
                        }, child: Text("Login")),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      )
    );
  }
}
