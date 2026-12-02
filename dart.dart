class MaterialItem {
  int numero;
  String compartimento;
  String nome;
  int qtdPrevista;
  int qtdConferida;
  bool conferido;
  String situacao; // 'OK', 'Alteração / Faltando', 'Em Manutenção'
  String lacreSerie;
  String observacoes;

  MaterialItem({
    required this.numero,
    required this.compartimento,
    required this.nome,
    required this.qtdPrevista,
    required this.qtdConferida,
    this.conferido = true,
    this.situacao = 'OK',
    this.lacreSerie = '',
    this.observacoes = '',
  });

  static List<MaterialItem> listaPadraoAB() {
    return [
      MaterialItem(numero: 1, compartimento: 'Cabine & Comunicação', nome: 'Rádio Transceptor Móvel VHF/UHF (Fixo na Viatura)', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Freq. 193 Operacional'),
      MaterialItem(numero: 2, compartimento: 'Cabine & Comunicação', nome: 'Rádio Transceptor Portátil HT c/ Bateria Sobressalente', qtdPrevista: 3, qtdConferida: 3, lacreSerie: 'Nº 4012, 4015, 4019'),
      MaterialItem(numero: 3, compartimento: 'Cabine & Comunicação', nome: 'Lanterna Tática Recarregável LED Alta Potência', qtdPrevista: 2, qtdConferida: 2, lacreSerie: 'Patrimônio 18.231'),
      MaterialItem(numero: 4, compartimento: 'Cabine & Comunicação', nome: 'Extintor de Incêndio Veicular Pó ABC 4kg', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Val: 11/2028 - Lacre 8831'),
      MaterialItem(numero: 5, compartimento: 'Incêndio & Ataque', nome: 'Mangueira de Incêndio 1.1/2" (38mm) Tipo 2 - 15m', qtdPrevista: 8, qtdConferida: 8, lacreSerie: 'Teste Hidro: 12/2025'),
      MaterialItem(numero: 6, compartimento: 'Incêndio & Ataque', nome: 'Mangueira de Incêndio 2.1/2" (65mm) Tipo 2 - 15m', qtdPrevista: 6, qtdConferida: 6, lacreSerie: 'Teste Hidro: 12/2025'),
      MaterialItem(numero: 7, compartimento: 'Incêndio & Ataque', nome: 'Esguicho Regulável Vazão Variável 1.1/2" (Vipor)', qtdPrevista: 2, qtdConferida: 2, lacreSerie: 'Akron Brass #912'),
      MaterialItem(numero: 8, compartimento: 'Entrada Forçada', nome: 'Alavanca Halligan Bar Aço Forjado 36" (91cm)', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Original Paratech'),
      MaterialItem(numero: 9, compartimento: 'Entrada Forçada', nome: 'Motosserra para Salvamento e Resgate a Gasolina', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Stihl MS 462 - Nº 8432'),
      MaterialItem(numero: 10, compartimento: 'APH & Resgate', nome: 'Desfibrilador Externo Automático (DEA) com Eletrodos', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Philips HS1 - Val: 03/2027'),
      MaterialItem(numero: 11, compartimento: 'Proteção Respiratória', nome: 'Conjunto Autônomo EPR Ar Comprimido 300 Bar', qtdPrevista: 4, qtdConferida: 4, lacreSerie: 'Dräger PSS 5000'),
      MaterialItem(numero: 12, compartimento: 'Salvamento em Altura', nome: 'Fita Tubular de Ancoragem 25mm de 5 Metros', qtdPrevista: 4, qtdConferida: 4, lacreSerie: 'Padrão Salvamento'),
      MaterialItem(numero: 13, compartimento: 'Desencarceramento & Teto', nome: 'Conjunto Desencarcerador Hidráulico Combinado', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Holmatro CT 5150'),
    ];
  }

  static List<MaterialItem> listaPadraoUR() {
    return [
      MaterialItem(numero: 1, compartimento: 'Cabine & Condução', nome: 'Rádio Transceptor Móvel VHF/UHF Veicular', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Freq. Cobom 193'),
      MaterialItem(numero: 2, compartimento: 'Oxigenoterapia & Vias Aéreas', nome: 'Cilindro Fixo de Oxigênio Medicinal 10L / 150 Bar', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Carga: 150 Bar'),
      MaterialItem(numero: 3, compartimento: 'Oxigenoterapia & Vias Aéreas', nome: 'Reanimador Manual Adulto (Ambu) c/ Reservatório', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Silicone autoclavável'),
      MaterialItem(numero: 4, compartimento: 'Imobilização & Pranchamento', nome: 'Prancha Rígida Longa Adulto em Polietileno c/ Pinos', qtdPrevista: 2, qtdConferida: 2, lacreSerie: 'Carga máx: 180 kg'),
      MaterialItem(numero: 5, compartimento: 'Imobilização & Pranchamento', nome: 'Maca Retrátil Articulada com Rodízios e Travas', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Capacidade 250 kg'),
      MaterialItem(numero: 6, compartimento: 'Bolsas de APH & Monitorização', nome: 'Desfibrilador Externo Automático (DEA) Operacional', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Philips HeartStart'),
      MaterialItem(numero: 7, compartimento: 'Bolsas de APH & Monitorização', nome: 'Bolsa de Resgate e Emergência Padrão APH (Kit Trauma)', qtdPrevista: 1, qtdConferida: 1, lacreSerie: 'Lacre #5201'),
      MaterialItem(numero: 8, compartimento: 'Salvamento Leve & Desencarceramento', nome: 'Corta-cinto de Segurança e Quebra-vidro de Impacto', qtdPrevista: 2, qtdConferida: 2, lacreSerie: 'Cabine e salão'),
    ];
  }
}