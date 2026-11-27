/// Limite do arquivo da nuvem (ERR-10): acima disso não é baixado.
const syncFileMaxBytes = 50 * 1024 * 1024;

/// Um arquivo `diving_down_sync.json` na pasta do app da nuvem.
class CloudStat {
  const CloudStat({required this.id, required this.version, required this.createdTime, required this.size});

  final String id;

  /// Número que a nuvem aumenta a cada mudança do arquivo (base do ERR-05).
  final int version;
  final DateTime createdTime;

  /// Em bytes.
  final int size;
}

/// `id` e `version` depois de gravar.
typedef CloudVersion = ({String id, int version});

enum CloudErrorKind {
  /// Sem espaço na nuvem (ERR-06).
  noSpace,

  /// Acesso recusado mesmo depois de renovar o token (CONN-06).
  unauthorized,

  /// Sem rede, tempo esgotado, limite de chamadas, erro do servidor (ERR-01).
  offline,
}

/// Erro da nuvem. Só o tipo: nunca o corpo da resposta, cabeçalhos ou token (segurança, item 9).
class CloudError implements Exception {
  const CloudError(this.kind);

  final CloudErrorKind kind;

  @override
  String toString() => 'CloudError(${kind.name})';
}

/// O arquivo de sincronização na pasta oculta do app (SYNC-08), igual para qualquer nuvem.
abstract class CloudFile {
  /// Todos os arquivos com o nome do arquivo de sincronização (podem ser dois, criados ao mesmo tempo).
  Future<List<CloudStat>> stat();

  /// O conteúdo; para com `SyncFileError.damaged` se passar de [syncFileMaxBytes].
  Future<List<int>> download(String id);

  Future<CloudVersion> create(List<int> bytes);

  Future<CloudVersion> update(String id, List<int> bytes);

  /// Só para os duplicados.
  Future<void> delete(String id);
}
