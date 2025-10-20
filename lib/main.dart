import 'package:flutter/material.dart';
import 'comps.dart';
import 'package:gap/gap.dart';
import 'package:file_picker/file_picker.dart';

void main() {
  runApp(const MyHomePage());
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final GlobalKey<ScaffoldMessengerState> gkey = GlobalKey();             

  void runFile(BuildContext context) async {
    FilePickerResult? reso = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.audio,
    );
    if (reso != null) {
      PlatformFile file = reso.files.first;
    } else {
      gkey.currentState?.showSnackBar(
        SnackBar(
          content: Text('User denied file selection.'),
          action: SnackBarAction(
            label: 'Ok',
            onPressed: () {},
          ), 
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
  return MaterialApp(
    title: 'Flutter Demo',
    scaffoldMessengerKey: gkey,
    home: Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text('smp', style: getTextStyling(0, context)),
            Text('simple music player', style: getTextStyling(1, context)),
            Gap(15),
            FilledButton.tonal(
              onPressed: () async {
                runFile(context);
              },
              child: Text('Continue with File'),
            ),
            Gap(10),
            FilledButton.tonal(
              onPressed: () {},
              child: Text('Continue with URL'),
            ),
          ],
        ),
      ),
    ),
   );
  }
}
