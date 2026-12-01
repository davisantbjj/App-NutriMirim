/// Recarrega a página no navegador; no Android/iOS não faz nada.
///
/// Usado no logout: no navegador, o plugin do Firestore guarda para sempre a
/// instância criada na primeira vez, e depois do `terminate()` ela não volta
/// a funcionar (o próximo login falhava com "Não foi possível carregar seu
/// perfil"). Recarregar cria uma instância nova, já com o cache apagado.
library;

export 'recarregar_pagina_stub.dart'
    if (dart.library.js_interop) 'recarregar_pagina_web.dart';
