import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'project_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final dir = await getApplicationDocumentsDirectory();
  runApp(Studio(prefs: prefs, store: ProjectStore(Directory(p.join(dir.path,'projects')))));
}
class Studio extends StatefulWidget {
  final SharedPreferences prefs;
  final ProjectStore store;
  const Studio({super.key, required this.prefs, required this.store});
  @override State<Studio> createState() => _StudioState();
}
class _StudioState extends State<Studio> {
  late ThemeMode mode = ThemeMode.values.firstWhere((v) => v.name == widget.prefs.getString('theme'), orElse: () => ThemeMode.system);
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'Munzir HTML App Studio', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.teal, brightness: Brightness.light, useMaterial3: true),
    darkTheme: ThemeData(colorSchemeSeed: Colors.teal, brightness: Brightness.dark, useMaterial3: true), themeMode: mode,
    home: Projects(store: widget.store, mode: mode, onTheme: (v) { setState(() => mode = v); widget.prefs.setString('theme',v.name); }),
  );
}
class Projects extends StatefulWidget {
  final ProjectStore store; final ThemeMode mode; final ValueChanged<ThemeMode> onTheme;
  const Projects({super.key, required this.store, required this.mode, required this.onTheme});
  @override State<Projects> createState() => _ProjectsState();
}
class _ProjectsState extends State<Projects> {
  late Future<List<Directory>> projects = widget.store.list();
  bool busy = false;
  void refresh() => setState(() => projects = widget.store.list());
  void message(Object e) { if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
  Future<void> add() async {
    setState(() => busy = true);
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['html','htm','zip']);
      final path = result?.files.single.path;
      if(path != null) { await widget.store.import(File(path)); if(mounted) refresh(); }
    } catch(e) { message(e); } finally { if(mounted) setState(() => busy = false); }
  }
  String name(Directory d) => p.basename(d.path).replaceFirst(RegExp(r'-\d+-\d+$'),'');
  Future<void> remove(Directory d) async {
    final ok = await showDialog<bool>(context: context,builder: (c) => AlertDialog(title: Text('Delete ${name(d)}?'),content: const Text('This permanently removes the local copy.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Delete'))]));
    if(ok == true) { try { await widget.store.remove(d); if(mounted) refresh(); } catch(e) { message(e); } }
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('HTML App Studio'),actions:[PopupMenuButton<ThemeMode>(tooltip:'Theme',initialValue:widget.mode,onSelected:widget.onTheme,itemBuilder:(_)=>ThemeMode.values.map((v)=>PopupMenuItem(value:v,child:Text(v.name))).toList())]),
    floatingActionButton: FloatingActionButton.extended(onPressed:busy?null:add,icon:const Icon(Icons.add),label:const Text('Import')),
    body: SafeArea(child: Column(children:[if(busy) const LinearProgressIndicator(),Expanded(child:FutureBuilder<List<Directory>>(future:projects,builder:(context,s){
      if(s.hasError) return Center(child:Text('Storage error: ${s.error}'));
      if(!s.hasData) return const Center(child:CircularProgressIndicator());
      if(s.data!.isEmpty) return const Center(child:Padding(padding:EdgeInsets.all(24),child:Text('No projects yet. Import an HTML file or a ZIP with index.html at its root.',textAlign:TextAlign.center)));
      return ListView.builder(padding:const EdgeInsets.only(bottom:90),itemCount:s.data!.length,itemBuilder:(c,i){final d=s.data![i];return Card(child:ListTile(leading:const Icon(Icons.code),title:Text(name(d)),subtitle:const Text('Local HTML project'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>Runner(project:d,title:name(d)))),trailing:IconButton(tooltip:'Delete project',icon:const Icon(Icons.delete_outline),onPressed:()=>remove(d))));});
    }))])),
  );
}
class Runner extends StatefulWidget {
  final Directory project; final String title;
  const Runner({super.key,required this.project,required this.title});
  @override State<Runner> createState()=>_RunnerState();
}
class _RunnerState extends State<Runner> {
  bool full=false; InAppWebViewController? controller;
  late final String entry = p.join(widget.project.path,'index.html');
  late final String base = Uri.directory(widget.project.path).toString();
  bool allowed(WebUri? url) => url != null && url.toString().startsWith(base) && url.scheme == 'file' && p.isWithin(widget.project.path,p.normalize(Uri.parse(url.toString()).toFilePath()));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:full?null:AppBar(title:Text(widget.title),actions:[IconButton(tooltip:'Reload',onPressed:()=>controller?.reload(),icon:const Icon(Icons.refresh)),IconButton(tooltip:'Full screen',onPressed:()=>setState(()=>full=true),icon:const Icon(Icons.fullscreen))]),
    body:SafeArea(child:Stack(children:[InAppWebView(
      initialUrlRequest:URLRequest(url:WebUri(Uri.file(entry).toString())),
      initialSettings:InAppWebViewSettings(javaScriptEnabled:true,allowFileAccess:true,allowFileAccessFromFileURLs:false,allowUniversalAccessFromFileURLs:false,allowContentAccess:false,blockNetworkLoads:true,useShouldOverrideUrlLoading:true,javaScriptCanOpenWindowsAutomatically:false,supportMultipleWindows:false,incognito:true,allowingReadAccessTo:WebUri(base),contentBlockers:[ContentBlocker(trigger:ContentBlockerTrigger(urlFilter:r'^https?://'),action:ContentBlockerAction(type:ContentBlockerActionType.BLOCK))]),
      onWebViewCreated:(c)=>controller=c,
      shouldOverrideUrlLoading:(c,a) async=>allowed(a.request.url)?NavigationActionPolicy.ALLOW:NavigationActionPolicy.CANCEL,
      onPermissionRequest:(c,r) async=>PermissionResponse(resources:r.resources,action:PermissionResponseAction.DENY),
    ),if(full) Positioned(top:8,right:8,child:FloatingActionButton.small(heroTag:null,tooltip:'Exit full screen',onPressed:()=>setState(()=>full=false),child:const Icon(Icons.fullscreen_exit)))])),
  );
}
