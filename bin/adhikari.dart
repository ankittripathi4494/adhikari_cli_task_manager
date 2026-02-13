import 'package:args/args.dart';
import 'package:dcli/dcli.dart'; // Just for colors if needed here
import '../lib/task_service.dart';

void main(List<String> arguments) {
  final parser = ArgParser();
  final service = TaskService();

  // Define Commands
  final addCommand = parser.addCommand('add');
  final studyCommand = parser.addCommand('study');
  final listCommand = parser.addCommand('list');
  final reviseCommand = parser.addCommand('revise');

  // Define Flags for 'add'
  addCommand.addOption('sub', abbr: 's', help: 'Subject Name');
  addCommand.addOption('topic', abbr: 't', help: 'Topic Name');
  addCommand.addOption('pri', abbr: 'p', help: 'Priority (1-3)');

  // Define Flags for 'study'
  studyCommand.addOption('id', abbr: 'i', help: 'Task ID to mark as studied');

  try {
    final results = parser.parse(arguments);

    if (results.command == null) {
      _printUsage(parser);
      return;
    }

    switch (results.command!.name) {
      case 'add':
        final sub = results.command!['sub']?? ask("Enter Subject:- ");
        final topic = results.command!['topic']?? ask("Enter Topic:- ");
        final pri = int.tryParse(results.command!['pri'] ?? '2') ?? 2;

        if (sub != null && topic != null) {
          service.addTask(sub, topic, pri);
        } else {
          print(red('Error: Subject (-s) and Topic (-t) are required.'));
        }
        break;

      case 'list':
        service.listAll();
        break;

      case 'study':
      final idStr= results.command!['id']??ask("Enter Id :- ");
        // final idStr = results.command!['id'];
        if (idStr != null) {
          final id = int.tryParse(idStr);
          if (id != null) service.markStudied(id);
        } else {
          print(red('Error: Provide Task ID (-i) to study.'));
        }
        break;

      case 'revise':
        service.showDueRevisions();
        break;

      default:
        _printUsage(parser);
    }
  } catch (e) {
    print(red('Error: $e'));
    _printUsage(parser);
  }
}

void _printUsage(ArgParser parser) {
  print(blue('Adhikari Study Scheduler (ASSist) - Commands:'));
  print('  dart run bin/adhikari.dart add -s "History" -t "Mughals"');
  print('  dart run bin/adhikari.dart list');
  print('  dart run bin/adhikari.dart study -i 1');
  print('  dart run bin/adhikari.dart revise');
}
