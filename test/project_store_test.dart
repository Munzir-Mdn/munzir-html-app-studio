import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:munzir_html_app_studio/project_store.dart';
void main(){
 test('reject traversal and absolute paths',(){for(final n in ['../x','a/../../x','/x','C:/x','a\\..\\x']){expect(()=>safeEntry(n),throwsFormatException);}});
 test('allow relative asset',(){expect(safeEntry('assets/logo.png'),'assets/logo.png');});
 test('import and delete HTML',() async {final tmp=await Directory.systemTemp.createTemp();try{final f=File('${tmp.path}/demo.html');await f.writeAsString('<h1>Demo</h1>');final store=ProjectStore(Directory('${tmp.path}/projects'));final d=await store.import(f);expect(await File('${d.path}/index.html').readAsString(),'<h1>Demo</h1>');expect(await store.list(),hasLength(1));await store.remove(d);expect(await store.list(),isEmpty);}finally{await tmp.delete(recursive:true);}});
}
