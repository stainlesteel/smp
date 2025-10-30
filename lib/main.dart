import 'package:flutter/material.dart';
import 'comps.dart';
import 'package:gap/gap.dart';
import 'package:file_picker/file_picker.dart';
import 'pages.dart';
import 'package:metadata_god/metadata_god.dart';
import 'package:provider/provider.dart';

final GlobalKey<NavigatorState> navkey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MetadataGod.initialize();
  runApp(
    ChangeNotifierProvider(
      create: (context) => AudioManager(),
      child: const APP(),
    )
  );
}

class APP extends StatelessWidget {
  const APP({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      navigatorKey: navkey,
      home: MyHomePage(),
     );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  Future<PlatformFile?> runFile(BuildContext context) async {

    FilePickerResult? reso = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.audio,
    );
    if (reso != null) {
      PlatformFile file = reso.files.first;
      return file;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('User denied file selection.'),
          action: SnackBarAction(
            label: 'Ok',
            onPressed: () {},
          ), 
        ),
      );
      return null;
    }
  }
// TODO: finish this function
  Future<void> getUrl(BuildContext context) {
    final _key = GlobalKey<FormState>();

    List<Widget> _page = [
      Form(
        key: _key,
        child: Column(
          children: <Widget>[
            TextFormField(
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Cant use this!';
                } else {
                  return value;
                };
              },
            ),

          ],
        ),
      ),
    ]; 

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AvAlert(
          'Add Url',
          'Please.',
          <Widget>[
            Text('dd'),
          ],
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget column1 = Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text('smp', style: getTextStyling(0, context)),
              Text('simple music player', style: getTextStyling(1, context)),
              Gap(15),
              Builder(
                builder: (BuildContext context) {
                  return FilledButton.tonal(
                    onPressed: () async {
                      var file = await runFile(context);
                      if (file == null) {
                        // do nothing
                      } else {
                        final reso = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MusicPage(data: file),
                          ),
                        );
                        if (reso == null) {
                          Provider.of<AudioManager>(context, listen: false).Playback();
                          Provider.of<AudioManager>(context, listen: false).Stop();
                        }
                      }
                    },
                    child: Text('Continue with File'),
                  );
                },
              ),
              Gap(10),
              FilledButton.tonal(
                onPressed:() {
                  getUrl(context);
                },
                child: Text('Continue with URL'),
              ),
            ],
          ),
        );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Builder(
          builder: (BuildContext context) => Scaffold(
          appBar: AppBar(),
          body: column1,
        ),
      ), 
    );
  }
}
