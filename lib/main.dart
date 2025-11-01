import 'package:flutter/material.dart';
import 'dart:io';
import 'comps.dart';
import 'package:gap/gap.dart';
import 'package:file_picker/file_picker.dart';
import 'pages.dart';
import 'package:metadata_god/metadata_god.dart';
import 'package:provider/provider.dart';
import 'package:mime/mime.dart';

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
  void initState() {
    super.initState();
  }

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

  Future<List<String>> getFolderPaths(String path) async {
    final dirc = Directory(path);
    final List<String> paths = [];
    
    final fileext = ['.mp3', '.wav', '.flac', '.ogg', '.m4a', '.aac', '.wma'];

    if (await dirc.exists()) {
      final conts = dirc.list(recursive: true, followLinks: false);
      print('got folder list');

      await for (final entity in conts) {
        final path = entity.path.toLowerCase();
        final ext = path.split('/').last;

        if (fileext.any((ext) => ext.endsWith(ext))) {
          paths.add(entity.path);
        }
      }
    }
    print('$paths');
    print('done with looking inside folder');
    return paths;
  }

  Future<List<String>?> getFolder(BuildContext context) async {
    print('asking for folder!');
    String? dir = await FilePicker.platform.getDirectoryPath(dialogTitle: 'Select Music Folder',);

    if (dir == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('User denied folder selection.'),
          action: SnackBarAction(
            label: 'Ok',
            onPressed: () {},
          ), 
        ),
      );
      return null;
    } else {
      print('getting file paths from folder.');
      final List<String> folder = await getFolderPaths(dir); 
      return folder;
    }
  }

  List<Widget> getUrlWidgets(BuildContext context) {
    final _key = GlobalKey<FormState>();
    TextEditingController fieldConts = TextEditingController();

    List<Widget> _page = [
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Form(
            key: _key,
            child: Column(
              children: <Widget>[
                TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Cant use this!';
                    }
                    return null;
                  },
                  controller: fieldConts,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              if (_key.currentState!.validate()) {
                Navigator.pop(context, '${fieldConts.text}');
              }
            },
            child: Text('Go!'),
          ),
        ],
      ),
    ]; 

    return _page;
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
                    child: Text('One Song (from File)'),
                  );
                },
              ),
              Gap(10),
              FilledButton.tonal(
                onPressed: () async {
                  List<Widget> _page = getUrlWidgets(context);
                  
                  String? url = await showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AvAlert(
                        'Add Url',
                        'Music metadata is not available when playing from a URL.',
                        _page,
                      );
                    }
                  );
                  if (url != null) {
                    final reso = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MusicPage(data: url),
                      ),
                    );
                    Provider.of<AudioManager>(context, listen: false).Playback();
                    Provider.of<AudioManager>(context, listen: false).Stop();
                    if (reso is Exception || reso is Error) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: ${reso.message}'),
                          action: SnackBarAction(
                            label: 'Ok',
                            onPressed: () {},
                          ), 
                        ),
                      );
                    }
                  } 
                },
                child: Text('One Song (from URL)'),
              ),
              FilledButton.tonal(
                onPressed: () async {
                  final List<String>? folderPaths = await getFolder(context);
                  print('$folderPaths');
                },
                child: Text('Playlist (from Folder)')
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
