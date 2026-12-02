import 'dart:io';
import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../models/material_item.dart';

class DadosConferencia {
  final String prefixoVtr;
  final String placa;
  final String data;
  final String turno;
  final String kmInicial;
  final String conferente;
  final String comandante;
  final String parecer;
  final String token;
  final String observacoes;
  final List<MaterialItem> materiais;

  DadosConferencia({
    required this.prefixoVtr,
    required this.placa,
    required this.data,
    required this.turno,
    required this.kmInicial,
    required this.conferente,
    required this.comandante,
    required this.parecer,
    required this.token,
    required this.observacoes,
    required this.materiais,
  });

  int get totalItens => materiais.length;
  int get itensOk => materiais.where((m) => m.situacao == 'OK').length;
  int get alteracoes => materiais.where((m) => m.situacao != 'OK').length;
}

class DriveExcelService {
  static const String nomeArquivoPadrao = 'Conferencia_Diaria_Viaturas.xlsx';
  static const String _mimeTypeXlsx =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [drive.DriveApi.driveFileScope],
  );

  GoogleSignInAccount? get usuarioAtual => _googleSignIn.currentUser;

  Future<GoogleSignInAccount?> entrarComGoogle() async {
    return await _googleSignIn.signIn();
  }

  Future<void> sairDaConta() async {
    await _googleSignIn.signOut();
  }

  /// Baixa o .xlsx atual do Google Drive (se existir)
  Future<({String? fileId, Uint8List? bytes})> _baixarExcelDoDrive(
      drive.DriveApi driveApi) async {
    final busca = await driveApi.files.list(
      q: "name = '$nomeArquivoPadrao' and trashed = false",
      spaces: 'drive',
      $fields: 'files(id, name)',
    );

    if (busca.files == null || busca.files!.isEmpty) {
      return (fileId: null, bytes: null);
    }

    final fileId = busca.files!.first.id;
    if (fileId == null) return (fileId: null, bytes: null);

    final media = await driveApi.files.get(
      fileId,
      downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;

    final List<int> buffer = [];
    await for (final chunk in media.stream) {
      buffer.addAll(chunk);
    }
    return (fileId: fileId, bytes: Uint8List.fromList(buffer));
  }

  /// Carrega os materiais salvos na aba da viatura dentro do .xlsx no Drive
  Future<List<MaterialItem>?> carregarMateriaisDoDrive(String prefixoVtr) async {
    final account = _googleSignIn.currentUser ?? await _googleSignIn.signIn();
    if (account == null) return null;

    final httpClient = await _googleSignIn.authenticatedClient();
    if (httpClient == null) return null;

    final driveApi = drive.DriveApi(httpClient);
    final arquivo = await _baixarExcelDoDrive(driveApi);
    if (arquivo.bytes == null) return null;

    final excel = Excel.decodeBytes(arquivo.bytes!);
    final nomeAba = prefixoVtr.trim();
    if (!excel.tables.containsKey(nomeAba)) return null;

    final sheet = excel[nomeAba];
    final List<MaterialItem> itensCarregados = [];
    bool lendoTabela = false;

    for (final row in sheet.rows) {
      final col0 = row.isNotEmpty ? (row[0]?.value?.toString().trim() ?? '') : '';
      if (col0 == 'Nº') {
        lendoTabela = true;
        continue;
      }
      if (lendoTabela) {
        final numItem = int.tryParse(col0);
        if (numItem == null) break; // Fim da tabela de materiais

        itensCarregados.add(
          MaterialItem(
            numero: numItem,
            compartimento: row.length > 1 ? (row[1]?.value?.toString() ?? '') : '',
            nome: row.length > 2 ? (row[2]?.value?.toString() ?? '') : '',
            qtdPrevista: int.tryParse(row.length > 3 ? (row[3]?.value?.toString() ?? '1') : '1') ?? 1,
            qtdConferida: int.tryParse(row.length > 4 ? (row[4]?.value?.toString() ?? '1') : '1') ?? 1,
            conferido: (row.length > 5 ? (row[5]?.value?.toString().toUpperCase() ?? 'TRUE') : 'TRUE') == 'TRUE',
            situacao: row.length > 6 ? (row[6]?.value?.toString() ?? 'OK') : 'OK',
            lacreSerie: row.length > 7 ? (row[7]?.value?.toString() ?? '') : '',
            observacoes: row.length > 8 ? (row[8]?.value?.toString() ?? '') : '',
          ),
        );
      }
    }

    return itensCarregados.isEmpty ? null : itensCarregados;
  }

  /// Constrói o arquivo .xlsx atualizado com a lista de materiais e o Histórico
  Uint8List _gerarBytesExcel(DadosConferencia dados, Uint8List? bytesExistentes) {
    final Excel excel = bytesExistentes != null
        ? Excel.decodeBytes(bytesExistentes)
        : Excel.createExcel();

    final nomeAbaVtr =
        dados.prefixoVtr.trim().isEmpty ? 'Viatura' : dados.prefixoVtr.trim();

    // Recria a aba da viatura para refletir inclusões, edições e exclusões de materiais
    if (excel.tables.containsKey(nomeAbaVtr)) {
      excel.delete(nomeAbaVtr);
    }
    final Sheet abaVtr = excel[nomeAbaVtr];
    if (bytesExistentes == null && excel.tables.containsKey('Sheet1')) {
      excel.delete('Sheet1');
    }

    // Cabeçalho da Viatura
    abaVtr.appendRow([TextCellValue('CONFERÊNCIA DIÁRIA DE MATERIAIS DE VIATURA')]);
    abaVtr.appendRow([
      TextCellValue('Viatura (Prefixo):'),
      TextCellValue(dados.prefixoVtr),
      TextCellValue('Placa:'),
      TextCellValue(dados.placa),
      TextCellValue('Data:'),
      TextCellValue(dados.data),
      TextCellValue('Turno / Escala:'),
      TextCellValue(dados.turno),
    ]);
    abaVtr.appendRow([
      TextCellValue('KM Odômetro:'),
      TextCellValue(dados.kmInicial),
      TextCellValue('Bombeiro Conferente:'),
      TextCellValue(dados.conferente),
      TextCellValue('Comandante VTR:'),
      TextCellValue(dados.comandante),
    ]);
    abaVtr.appendRow([
      TextCellValue('TOTAL DE ITENS'),
      IntCellValue(dados.totalItens),
      TextCellValue('CONFORME (OK)'),
      IntCellValue(dados.itensOk),
      TextCellValue('ALTERAÇÕES'),
      IntCellValue(dados.alteracoes),
      TextCellValue('Parecer Operacional:'),
      TextCellValue(dados.parecer),
    ]);
    abaVtr.appendRow([TextCellValue('')]);

    // Cabeçalho da Tabela de Materiais
    abaVtr.appendRow([
      TextCellValue('Nº'),
      TextCellValue('Compartimento'),
      TextCellValue('Equipamento / Material Operacional'),
      TextCellValue('Qtd Prev.'),
      TextCellValue('Qtd Conf.'),
      TextCellValue('Conf.'),
      TextCellValue('Situação / Condição'),
      TextCellValue('Lacre / Série / Validade'),
      TextCellValue('Observações / Ocorrências'),
    ]);

    // Linhas dos Materiais (já renumeradas sequencialmente)
    for (int i = 0; i < dados.materiais.length; i++) {
      final item = dados.materiais[i];
      item.numero = i + 1;
      abaVtr.appendRow([
        IntCellValue(item.numero),
        TextCellValue(item.compartimento),
        TextCellValue(item.nome),
        IntCellValue(item.qtdPrevista),
        IntCellValue(item.qtdConferida),
        TextCellValue(item.conferido ? 'TRUE' : 'FALSE'),
        TextCellValue(item.situacao),
        TextCellValue(item.lacreSerie),
        TextCellValue(item.observacoes),
      ]);
    }

    abaVtr.appendRow([TextCellValue('')]);
    abaVtr.appendRow([
      TextCellValue('Token de Homologação:'),
      TextCellValue(dados.token),
      TextCellValue('Observações Gerais:'),
      TextCellValue(dados.observacoes),
    ]);

    // Aba Histórico de Conferências
    final Sheet abaHist = excel['Histórico de Conferências'];
    if (abaHist.maxRows == 0) {
      abaHist.appendRow([
        TextCellValue('ID Registro'),
        TextCellValue('Data'),
        TextCellValue('Turno / Escala'),
        TextCellValue('Prefixo VTR'),
        TextCellValue('KM Inicial'),
        TextCellValue('Bombeiro Conferente'),
        TextCellValue('Comandante Homologador'),
        TextCellValue('Total Itens'),
        TextCellValue('Itens OK'),
        TextCellValue('Alterações'),
        TextCellValue('% Conformidade'),
        TextCellValue('Parecer do Comandante'),
        TextCellValue('Token de Homologação'),
        TextCellValue('Observações / Despacho Operacional'),
      ]);
    }

    final idRegistro =
        'CONF-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}';
    final percConformidade = dados.totalItens > 0
        ? '${((dados.itensOk / dados.totalItens) * 100).toStringAsFixed(1)}%'
        : '0.0%';

    abaHist.appendRow([
      TextCellValue(idRegistro),
      TextCellValue(dados.data),
      TextCellValue(dados.turno),
      TextCellValue(dados.prefixoVtr),
      TextCellValue(dados.kmInicial),
      TextCellValue(dados.conferente),
      TextCellValue(dados.comandante),
      IntCellValue(dados.totalItens),
      IntCellValue(dados.itensOk),
      IntCellValue(dados.alteracoes),
      TextCellValue(percConformidade),
      TextCellValue(dados.parecer),
      TextCellValue(dados.token),
      TextCellValue(dados.observacoes),
    ]);

    final encoded = excel.encode();
    if (encoded == null) {
      throw Exception('Falha ao gerar arquivo Excel (.xlsx).');
    }
    return Uint8List.fromList(encoded);
  }

  /// Envia o arquivo .xlsx atualizado para o Google Drive do usuário
  Future<String> salvarExcelNoDrive(DadosConferencia dados) async {
    final account = _googleSignIn.currentUser ?? await _googleSignIn.signIn();
    if (account == null) {
      throw Exception('Login com Google cancelado.');
    }

    final httpClient = await _googleSignIn.authenticatedClient();
    if (httpClient == null) {
      throw Exception('Não foi possível autenticar no Google Drive.');
    }

    final driveApi = drive.DriveApi(httpClient);
    final existente = await _baixarExcelDoDrive(driveApi);
    final bytesAtualizados = _gerarBytesExcel(dados, existente.bytes);

    final dir = await getTemporaryDirectory();
    final arquivoLocal = File('${dir.path}/$nomeArquivoPadrao');
    await arquivoLocal.writeAsBytes(bytesAtualizados, flush: true);

    final mediaUpload = drive.Media(
      arquivoLocal.openRead(),
      bytesAtualizados.length,
    );

    if (existente.fileId != null) {
      final meta = drive.File()..name = nomeArquivoPadrao;
      final res = await driveApi.files.update(
        meta,
        existente.fileId!,
        uploadMedia: mediaUpload,
      );
      return res.name ?? nomeArquivoPadrao;
    } else {
      final meta = drive.File()
        ..name = nomeArquivoPadrao
        ..mimeType = _mimeTypeXlsx;
      final res = await driveApi.files.create(
        meta,
        uploadMedia: mediaUpload,
      );
      return res.name ?? nomeArquivoPadrao;
    }
  }
}