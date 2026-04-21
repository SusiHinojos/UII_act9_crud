import 'dart:io';

void main() async {
  print('====================================================');
  print('    Agente Interactivo de Git - Flutter / Dart      ');
  print('====================================================');

  // 1. Pedir el link del repositorio
  stdout.write('1. Introduce el link del nuevo repositorio de GitHub:\n> ');
  String? repoUrl = stdin.readLineSync();

  if (repoUrl == null || repoUrl.trim().isEmpty) {
    print('Error: El link del repositorio no puede estar vacío.');
    return;
  }
  repoUrl = repoUrl.trim();

  // 2. Pedir mensaje del commit
  stdout.write('\n2. Introduce el mensaje para el commit:\n> ');
  String? commitMessage = stdin.readLineSync();

  if (commitMessage == null || commitMessage.trim().isEmpty) {
    commitMessage = 'Primer commit'; // Default
  } else {
    commitMessage = commitMessage.trim();
  }

  // 3. Pedir el nombre de la rama o usar main por defecto
  stdout.write('\n3. Introduce el nombre de la rama (o presiona Enter para usar "main" por defecto):\n> ');
  String? branchName = stdin.readLineSync();

  if (branchName == null || branchName.trim().isEmpty) {
    branchName = 'main';
  } else {
    branchName = branchName.trim();
  }

  print('\nIniciando proceso de envío a GitHub...');
  print('----------------------------------------------------');

  try {
    // Inicializar git si no lo está
    if (!Directory('.git').existsSync()) {
      await runGitCommand(['init'], 'Inicializando git...');
    } else {
      print('El directorio ya es un repositorio git.');
    }

    // Agregar archivos
    await runGitCommand(['add', '.'], 'Añadiendo archivos...');

    // Hacer el commit
    await runGitCommand(['commit', '-m', commitMessage], 'Haciendo commit...');

    // Configurar la rama
    await runGitCommand(['branch', '-M', branchName], 'Estableciendo rama "$branchName"...');

    // Configurar el remote origin
    var resultRemote = await Process.run('git', ['remote', 'get-url', 'origin']);
    if (resultRemote.exitCode == 0) {
      await runGitCommand(['remote', 'set-url', 'origin', repoUrl], 'Actualizando remote origin repo...');
    } else {
      await runGitCommand(['remote', 'add', 'origin', repoUrl], 'Añadiendo remote origin repo...');
    }

    // Hacer un push simple (para estudiantes, forzamos branch default origin)
    await runGitCommand(['push', '-u', 'origin', branchName], 'Enviando a GitHub...');

    print('====================================================');
    print('✅ ¡Repositorio enviado exitosamente a GitHub! 🎉');
    print('====================================================');

  } catch (e) {
    print('\n❌ Ocurrió un fallo: $e');
  }
}

Future<void> runGitCommand(List<String> args, String message) async {
  print(message);
  var result = await Process.run('git', args);
  
  // Ignorar error de commit si no hay nada que agregar o ya se agregó algo y no hubo cambios
  if (result.exitCode != 0) {
    String outputResult = result.stdout.toString() + result.stderr.toString();
    if (args.contains('commit') && (outputResult.contains('nothing to commit') || outputResult.contains('no changes added to commit'))) {
      print('Ningún archivo modificado para hacer commit. Continuando de todos modos...');
    } else {
      throw Exception('\nComando "git ${args.join(' ')}" falló.\nDetalles: $outputResult');
    }
  }
}
