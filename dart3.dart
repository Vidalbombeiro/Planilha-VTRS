import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models/material_item.dart';
import 'services/drive_excel_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppConferenciaViatura());
}

class AppConferenciaViatura extends StatelessWidget {
  const AppConferenciaViatura({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Conferência de Viatura',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.red,
        useMaterial3: true,
      ),
      home: const TelaConferenciaCompleta(),
    );
  }
}

class TelaConferenciaCompleta extends StatefulWidget {
  const TelaConferenciaCompleta({super.key});

  @override
  State<TelaConferenciaCompleta> createState() =>
      _TelaConferenciaCompletaState();
}

class _TelaConferenciaCompletaState extends State<TelaConferenciaCompleta> {
  final _formKey = GlobalKey<FormState>();
  final _driveService = DriveExcelService();

  int _abaSelecionada = 0;
  bool _salvando = false;
  bool _carregandoDrive = false;

  String _viaturaSelecionada = 'AB-09305';
  final _placaCtrl = TextEditingController(text: 'CFY-4813');
  final _dataCtrl = TextEditingController(
    text: DateFormat('dd/MM/yyyy').format(DateTime.now()),
  );
  final _turnoCtrl = TextEditingController(text: 'Prontidão Amarela');
  final _kmCtrl = TextEditingController(text: '48.250');
  final _conferenteCtrl = TextEditingController();
  final _comandanteCtrl = TextEditingController();
  final _parecerCtrl =
      TextEditingController(text: 'HOMOLOGADO - 100% OPERACIONAL');
  final _tokenCtrl = TextEditingController(text: 'CMD-VTR-OK');
  final _obsCtrl = TextEditingController();

  late List<MaterialItem> _materiais;

  @override
  void initState() {
    super.initState();
    _materiais = MaterialItem.listaPadraoAB();
  }

  @override
  void dispose() {
    _placaCtrl.dispose();
    _dataCtrl.dispose();
    _turnoCtrl.dispose();
    _kmCtrl.dispose();
    _conferenteCtrl.dispose();
    _comandanteCtrl.dispose();
    _parecerCtrl.dispose();
    _tokenCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  void _trocarViatura(String novaVtr) {
    setState(() {
      _viaturaSelecionada = novaVtr;
      if (novaVtr == 'AB-09305') {
        _placaCtrl.text = 'CFY-4813';
        _materiais = MaterialItem.listaPadraoAB();
      } else {
        _placaCtrl.text = 'FMW-4470';
        _materiais = MaterialItem.listaPadraoUR();
      }
    });
  }

  Future<void> _carregarListaDoDrive() async {
    setState(() => _carregandoDrive = true);
    try {
      final listaDrive =
          await _driveService.carregarMateriaisDoDrive(_viaturaSelecionada);
      if (!mounted) return;
      if (listaDrive != null && listaDrive.isNotEmpty) {
        setState(() => _materiais = listaDrive);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${listaDrive.length} materiais carregados do Google Drive!'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Nenhum arquivo anterior encontrado no Drive; usando lista padrão.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao buscar no Drive: $e')),
      );
    } finally {
      if (mounted) setState(() => _carregandoDrive = false);
    }
  }

  /// Abre janela para CRIAR ou EDITAR um material
  Future<void> _abrirDialogoMaterial({MaterialItem? itemExistente, int? index}) async {
    final compCtrl = TextEditingController(
        text: itemExistente?.compartimento ?? 'Cabine & Comunicação');
    final nomeCtrl = TextEditingController(text: itemExistente?.nome ?? '');
    final qtdPrevCtrl = TextEditingController(
        text: (itemExistente?.qtdPrevista ?? 1).toString());
    final qtdConfCtrl = TextEditingController(
        text: (itemExistente?.qtdConferida ?? 1).toString());
    final lacreCtrl =
        TextEditingController(text: itemExistente?.lacreSerie ?? '');
    final obsItemCtrl =
        TextEditingController(text: itemExistente?.observacoes ?? '');
    String situacao = itemExistente?.situacao ?? 'OK';

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              title: Text(itemExistente == null
                  ? 'Acrescentar Material'
                  : 'Editar Material #${itemExistente.numero}'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: compCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Compartimento'),
                    ),
                    TextField(
                      controller: nomeCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Equipamento / Material'),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtdPrevCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Qtd Prev.'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: qtdConfCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Qtd Conf.'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: situacao,
                      decoration:
                          const InputDecoration(labelText: 'Situação / Condição'),
                      items: const [
                        DropdownMenuItem(value: 'OK', child: Text('OK')),
                        DropdownMenuItem(
                            value: 'Alteração / Faltando',
                            child: Text('Alteração / Faltando')),
                        DropdownMenuItem(
                            value: 'Em Manutenção',
                            child: Text('Em Manutenção')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setStateDialog(() => situacao = val);
                        }
                      },
                    ),
                    TextField(
                      controller: lacreCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Lacre / Série / Validade'),
                    ),
                    TextField(
                      controller: obsItemCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Observações / Ocorrências'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () {
                    if (nomeCtrl.text.trim().isEmpty) return;
                    final novoItem = MaterialItem(
                      numero: itemExistente?.numero ?? (_materiais.length + 1),
                      compartimento: compCtrl.text.trim(),
                      nome: nomeCtrl.text.trim(),
                      qtdPrevista: int.tryParse(qtdPrevCtrl.text.trim()) ?? 1,
                      qtdConferida: int.tryParse(qtdConfCtrl.text.trim()) ?? 1,
                      conferido: true,
                      situacao: situacao,
                      lacreSerie: lacreCtrl.text.trim(),
                      observacoes: obsItemCtrl.text.trim(),
                    );
                    setState(() {
                      if (index != null) {
                        _materiais[index] = novoItem;
                      } else {
                        _materiais.add(novoItem);
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _excluirMaterial(int index) {
    final item = _materiais[index];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Material'),
        content: Text('Deseja remover "${item.nome}" da lista desta viatura?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                _materiais.removeAt(index);
              });
              Navigator.pop(ctx);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  Future<void> _salvarTudoNoDrive() async {
    if (_conferenteCtrl.text.trim().isEmpty ||
        _comandanteCtrl.text.trim().isEmpty) {
      setState(() => _abaSelecionada = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Preencha os nomes do Bombeiro Conferente e do Comandante antes de salvar.'),
        ),
      );
      return;
    }

    setState(() => _salvando = true);
    try {
      final dados = DadosConferencia(
        prefixoVtr: _viaturaSelecionada,
        placa: _placaCtrl.text.trim(),
        data: _dataCtrl.text.trim(),
        turno: _turnoCtrl.text.trim(),
        kmInicial: _kmCtrl.text.trim(),
        conferente: _conferenteCtrl.text.trim(),
        comandante: _comandanteCtrl.text.trim(),
        parecer: _parecerCtrl.text.trim(),
        token: _tokenCtrl.text.trim(),
        observacoes: _obsCtrl.text.trim(),
        materiais: _materiais,
      );

      final arquivo = await _driveService.salvarExcelNoDrive(dados);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Planilha "$arquivo" salva no Google Drive com ${_materiais.length} materiais e histórico atualizado!'),
          backgroundColor: Colors.green[700],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar: $e'),
          backgroundColor: Colors.red[700],
        ),
      );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = _driveService.usuarioAtual;
    final total = _materiais.length;
    final ok = _materiais.where((m) => m.situacao == 'OK').length;
    final alt = total - ok;

    return Scaffold(
      appBar: AppBar(
        title: Text('Viatura $_viaturaSelecionada'),
        actions: [
          IconButton(
            tooltip: 'Carregar lista salva do Google Drive',
            icon: _carregandoDrive
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_download),
            onPressed: _carregandoDrive ? null : _carregarListaDoDrive,
          ),
          IconButton(
            tooltip: usuario == null ? 'Conectar Google' : usuario.email,
            icon: Icon(usuario == null
                ? Icons.account_circle_outlined
                : Icons.account_circle),
            onPressed: () async {
              if (usuario == null) {
                await _driveService.entrarComGoogle();
              } else {
                await _driveService.sairDaConta();
              }
              setState(() {});
            },
          ),
        ],
      ),
      body: _abaSelecionada == 0
          ? _buildAbaDados(total, ok, alt)
          : _buildAbaMateriais(total, ok, alt),
      floatingActionButton: _abaSelecionada == 1
          ? FloatingActionButton.extended(
              onPressed: () => _abrirDialogoMaterial(),
              icon: const Icon(Icons.add),
              label: const Text('Acrescentar Material'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _abaSelecionada,
        onDestinationSelected: (idx) => setState(() => _abaSelecionada = idx),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.assignment_ind),
            label: 'Dados & Nomes',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('$total'),
              child: const Icon(Icons.checklist),
            ),
            label: 'Materiais',
          ),
        ],
      ),
    );
  }

  Widget _buildAbaDados(int total, int ok, int alt) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('Total: $total',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('OK: $ok',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.green)),
                  Text('Alterações: $alt',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.orange)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _viaturaSelecionada,
            decoration: const InputDecoration(labelText: 'Viatura (Prefixo)'),
            items: const [
              DropdownMenuItem(value: 'AB-09305', child: Text('AB-09305')),
              DropdownMenuItem(value: 'UR-09305', child: Text('UR-09305')),
            ],
            onChanged: (v) {
              if (v != null) _trocarViatura(v);
            },
          ),
          TextFormField(
            controller: _placaCtrl,
            decoration: const InputDecoration(labelText: 'Placa'),
          ),
          TextFormField(
            controller: _dataCtrl,
            decoration: const InputDecoration(labelText: 'Data'),
          ),
          TextFormField(
            controller: _turnoCtrl,
            decoration: const InputDecoration(labelText: 'Turno / Escala'),
          ),
          TextFormField(
            controller: _kmCtrl,
            decoration: const InputDecoration(labelText: 'KM Odômetro'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _conferenteCtrl,
            decoration: const InputDecoration(
              labelText: 'Bombeiro Conferente (vai para o Histórico)',
            ),
          ),
          TextFormField(
            controller: _comandanteCtrl,
            decoration: const InputDecoration(
              labelText: 'Comandante Homologador (vai para o Histórico)',
            ),
          ),
          TextFormField(
            controller: _parecerCtrl,
            decoration:
                const InputDecoration(labelText: 'Parecer do Comandante'),
          ),
          TextFormField(
            controller: _tokenCtrl,
            decoration:
                const InputDecoration(labelText: 'Token de Homologação'),
          ),
          TextFormField(
            controller: _obsCtrl,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Observações Gerais'),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _salvando ? null : _salvarTudoNoDrive,
            icon: _salvando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload),
            label: Text(_salvando
                ? 'Salvando no Drive...'
                : 'Salvar .XLSX no Google Drive'),
          ),
        ],
      ),
    );
  }

  Widget _buildAbaMateriais(int total, int ok, int alt) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Itens: $total | OK: $ok | Alterações: $alt'),
              TextButton.icon(
                onPressed: _salvando ? null : _salvarTudoNoDrive,
                icon: const Icon(Icons.cloud_upload, size: 18),
                label: const Text('Salvar Drive'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 84),
            itemCount: _materiais.length,
            itemBuilder: (context, index) {
              final item = _materiais[index];
              final isOk = item.situacao == 'OK';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  leading: Checkbox(
                    value: item.conferido,
                    onChanged: (val) {
                      setState(() {
                        item.conferido = val ?? false;
                      });
                    },
                  ),
                  title: Text(
                    '${index + 1}. ${item.nome}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${item.compartimento} • Qtd: ${item.qtdConferida}/${item.qtdPrevista}'),
                      if (item.lacreSerie.isNotEmpty)
                        Text('Lacre/Série: ${item.lacreSerie}'),
                      Text(
                        'Situação: ${item.situacao}',
                        style: TextStyle(
                          color: isOk ? Colors.green[700] : Colors.red[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Alterar material',
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _abrirDialogoMaterial(
                          itemExistente: item,
                          index: index,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Excluir material',
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _excluirMaterial(index),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}