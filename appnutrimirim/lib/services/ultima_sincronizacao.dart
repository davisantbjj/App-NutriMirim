import 'package:shared_preferences/shared_preferences.dart';

/// Data da última sincronização confirmada, guardada no aparelho por conta
/// (o Perfil mostrava "Ainda não sincronizado" toda vez que o app reabria).
/// Só a data e a hora: nenhum dado de criança.
String _chave(String uid) => 'nutrimirim.ultimaSincronizacao.$uid';

/// Nula se a conta nunca sincronizou neste aparelho ou se não deu para ler.
Future<DateTime?> lerUltimaSincronizacao(String uid) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_chave(uid));
    return texto == null ? null : DateTime.tryParse(texto);
  } catch (_) {
    return null;
  }
}

/// Guarda [quando]. Falhar aqui só deixa de lembrar a data.
Future<void> gravarUltimaSincronizacao(String uid, DateTime quando) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chave(uid), quando.toIso8601String());
  } catch (_) {}
}
