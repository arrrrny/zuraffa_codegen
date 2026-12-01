// A minimal external `zfa` plugin used by the end-to-end loader test.
//
// It speaks the [ZfaPluginContract] over stdio JSON-RPC (pluginApiVersion 1):
// read one JSON-RPC request line, answer with one contract result line. The
// host launches it as `dart sample_external_plugin.dart` — it imports nothing
// from the generator, which is the whole point of external discovery.
import 'dart:convert';
import 'dart:io';

void main() {
  final line = stdin.readLineSync();
  if (line == null) return;
  final request = jsonDecode(line) as Map<String, Object?>;
  final id = request['id'];
  final response = {
    'jsonrpc': '2.0',
    'id': id,
    'result': {
      'pluginApiVersion': 1,
      'pluginId': 'zfa.sample',
      'version': '0.1.0',
      'generatedFiles': [
        {'path': 'lib/sample.zfa.dart', 'contents': 'part of sample;'},
      ],
    },
  };
  stdout.writeln(jsonEncode(response));
}
