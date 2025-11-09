import 'package:flutter/material.dart';
import 'dart:io';
import 'comps.dart';
import 'package:gap/gap.dart';
import 'package:file_picker/file_picker.dart';
import 'pages.dart';
import 'package:metadata_god/metadata_god.dart';
import 'package:provider/provider.dart';
import 'package:adaptive_theme/adaptive_theme.dart';

final GlobalKey<NavigatorState> navkey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MetadataGod.initialize();
  final savedThemeMode = await AdaptiveTheme.getThemeMode();
  runApp(
    ChangeNotifierProvider(
      create: (context) => AudioManager(),
      child: APP(savedThemeMode: savedThemeMode),
    )
  );
}

class APP extends StatelessWidget {
  const APP({super.key, required this.savedThemeMode});
  final AdaptiveThemeMode? savedThemeMode;

  @override
  Widget build(BuildContext context) {
    return AdaptiveTheme(
      light: ThemeData.light(useMaterial3: true),
      dark: ThemeData.dark(useMaterial3: true),
      initial: savedThemeMode ?? AdaptiveThemeMode.system,
      builder: (theme, darkTheme) => MaterialApp(
        title: 'Flutter Demo',
        debugShowCheckedModeBanner: false,
        theme: theme,
        darkTheme: darkTheme,
        navigatorKey: navkey,
        home: MyHomePage(),
      ),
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

  Future<PlatformFile?> oneSong(context) async {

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

  Future<List<File>?> getMultipleSongs(BuildContext context) async {
    FilePickerResult? reso = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.audio,
    );

    if (reso == null) {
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
    } else {
      List<File> files  = reso.paths.map((path) => File(path!)).toList();
      return files;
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
                      var file = await oneSong(context);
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
              Gap(10),
              FilledButton.tonal(
                onPressed: () async {
                  String? warning = await showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AvAlert(
                        'Are you sure?',
                        'Not all features are available in this mode, like metadata, and bugs may still be available.',
                        <Widget>[
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context, 'yes!');
                            },
                            child: Text('I Understand'),
                          ),
                        ],
                      );
                    }
                  );
                  if (warning != null) {
                    final pathList = await getMultipleSongs(context);
                    if (pathList == null) {
                      // do nothing
                    } else {
                      final reso = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PlaylistPage(data: pathList),
                        ),
                      );
                      if (reso == null) {
                        Provider.of<AudioManager>(context, listen: false).Playback();
                        Provider.of<AudioManager>(context, listen: false).Stop();
                      }
                    }
                  }
                },
                child: Text('Playlist (manual selection)')
              ),
            ],
          ),
        );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Builder(
         builder: (BuildContext context) => Scaffold(
          appBar: AppBar(
            actions: <Widget>[
              MenuAnchor(
                menuChildren: <Widget>[
                  MenuItemButton(
                    onPressed: () {
                      final reso = Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SettingsPage(),
                        ),
                      );
                    },
                    child: const Text('Settings'),
                  ),
                ],
                builder: (_, MenuController controller, Widget? child) {
                  return IconButton(
                    onPressed: () {
                      if (controller.isOpen) {
                        controller.close();
                      } else {
                        controller.open();
                      }
                    },
                    icon: Icon(Icons.more_vert),
                  );
                },
              ),
            ],
          ),
          body: column1,
        ),
      ), 
    );
  }
}
