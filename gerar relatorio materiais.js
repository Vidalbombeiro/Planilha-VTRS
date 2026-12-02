function criarFormulariosABTS_e_UR() {
  criarFormularioABTS();
  criarFormularioUR();
}

function criarFormularioABTS() {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const form = FormApp.create('Conferência Diária - ABTS');

  form.setDescription(
    'Checklist diário exclusivo da viatura ABTS (Combate a Incêndio e Salvamento).\n' +
    'Os lançamentos são salvos na planilha vinculada para histórico.'
  );
  form.setDestination(FormApp.DestinationType.SPREADSHEET, ss.getId());

  // 1. Identificação
  form.addSectionHeaderItem().setTitle('1. Identificação do Plantão - ABTS');
  form.addDateItem().setTitle('Data da Conferência').setRequired(true);
  form.addListItem()
      .setTitle('Prontidão / Turno')
      .setChoiceValues(['Prontidão Verde', 'Prontidão Amarela', 'Prontidão Azul', 'DEJEM / Extra'])
      .setRequired(true);
  form.addTextItem().setTitle('Nome do Conferente (Posto/Grad. e Nome de Guerra)').setRequired(true);
  form.addTextItem().setTitle('Odômetro Atual (Km)').setRequired(true);
  form.addListItem()
      .setTitle('Nível de Combustível')
      .setChoiceValues(['Reserva', '1/4', '1/2', '3/4', 'Cheio (4/4)'])
      .setRequired(true);

  // 2. Cabine e Chassi
  form.addPageBreakItem().setTitle('2. Cabine, Painel e Rodagem (ABTS)');
  const itensCabineABTS = [
    'Nível de óleo do motor e água do radiador',
    'Sinais luminosos (giroflex / estrobos) e sirene',
    'Faróis, lanternas, setas e luz de ré',
    'Rádio transceptor (HT e móvel da viatura)',
    'Documentação da viatura e talão/prancheta',
    'Pneus (calibragem e estado visual) e estepe'
  ];
  adicionarItensStatus(form, itensCabineABTS);

  // 3. Equipamentos de Incêndio e Salvamento
  form.addPageBreakItem().setTitle('3. Materiais Operacionais (ABTS)');
  form.addParagraphTextItem()
      .setTitle('Cilindros EPR (Informe pressão em Bar/PSI e quantidade)')
      .setHelpText('Ex.: EPR 1: 290 bar | EPR 2: 285 bar | Reserva: 300 bar');

  const itensOperacionaisABTS = [
    'Mangueiras (1½" e 2½"), esguichos e chaves de mangueira',
    'Bomba de incêndio, manômetros, sucção e expedições',
    'Reserva de água / LGE (se aplicável)',
    'Ferramentas de sapa, corte e arrombamento (Machado, Halligan, Alavanca)',
    'Escada prolongável, cabos de salvamento e EPIs operacionais',
    'Ferramentas elétricas / desencarcerador / iluminação de cena'
  ];
  adicionarItensStatus(form, itensOperacionaisABTS);

  // 4. Fechamento
  form.addPageBreakItem().setTitle('4. Condição Final e Ciência (ABTS)');
  form.addMultipleChoiceItem()
      .setTitle('Condição Operacional da ABTS')
      .setChoiceValues(['APTA PARA SOCORRO', 'RESTRITA / ATENÇÃO (Com alteração)'])
      .setRequired(true);
  form.addParagraphTextItem()
      .setTitle('Descrição de Alterações ou Materiais Faltantes')
      .setHelpText('Deixe em branco se estiver tudo conforme.');
  form.addTextItem()
      .setTitle('Comandante da Prontidão / Ciente (Nome ou Token)')
      .setRequired(true);

  Logger.log('ABTS - Link para EDITAR: ' + form.getEditUrl());
  Logger.log('ABTS - Link para RESPONDER: ' + form.getPublishedUrl());
}

function criarFormularioUR() {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const form = FormApp.create('Conferência Diária - UR (Resgate)');

  form.setDescription(
    'Checklist diário exclusivo da Viatura de Resgate (UR / UR-19 - APH e Salvamento Leve).\n' +
    'Os lançamentos são salvos na planilha vinculada para histórico.'
  );
  form.setDestination(FormApp.DestinationType.SPREADSHEET, ss.getId());

  // 1. Identificação
  form.addSectionHeaderItem().setTitle('1. Identificação do Plantão - UR');
  form.addDateItem().setTitle('Data da Conferência').setRequired(true);
  form.addListItem()
      .setTitle('Prontidão / Turno')
      .setChoiceValues(['Prontidão Verde', 'Prontidão Amarela', 'Prontidão Azul', 'DEJEM / Extra'])
      .setRequired(true);
  form.addTextItem().setTitle('Nome do Conferente (Posto/Grad. e Nome de Guerra)').setRequired(true);
  form.addTextItem().setTitle('Odômetro Atual (Km)').setRequired(true);
  form.addListItem()
      .setTitle('Nível de Combustível')
      .setChoiceValues(['Reserva', '1/4', '1/2', '3/4', 'Cheio (4/4)'])
      .setRequired(true);

  // 2. Cabine e Salão de Resgate
  form.addPageBreakItem().setTitle('2. Cabine, Salão e Sistemas (UR)');
  const itensCabineUR = [
    'Nível de óleo do motor e água do radiador',
    'Sinais luminosos (giroflex / estrobos), sirene e iluminação interna',
    'Faróis, lanternas, setas e luz de ré',
    'Rádio transceptor (HT e móvel da viatura)',
    'Documentação da viatura, limpeza e higienização do salão',
    'Pneus (calibragem e estado visual) e estepe'
  ];
  adicionarItensStatus(form, itensCabineUR);

  // 3. Oxigênio e Materiais APH / Resgate
  form.addPageBreakItem().setTitle('3. Oxigênio e Materiais APH / Resgate (UR)');
  form.addParagraphTextItem()
      .setTitle('Cilindros de Oxigênio (Fixo e Portátil - Pressão / Quantidade)')
      .setHelpText('Ex.: O2 Fixo: 180 kgf/cm² | O2 Portátil 1: 160 kgf/cm²');

  const itensOperacionaisUR = [
    'Maca retrátil, prancha rígida, tirantes e jogo de colares cervicais',
    'Imobilizadores (KED / tala / imobilizador de cabeça)',
    'DEA (Desfibrilador), oxímetro de pulso e esfigmomanômetro/estetoscópio',
    'Bolsa de vias aéreas / aspirador / ambu / cânulas e máscaras de O2',
    'Mochila de trauma, curativos, gazes, ataduras e kit de parto/queimaduras',
    'Materiais de salvamento leve, extintor e sinalização viária'
  ];
  adicionarItensStatus(form, itensOperacionaisUR);

  // 4. Fechamento
  form.addPageBreakItem().setTitle('4. Condição Final e Ciência (UR)');
  form.addMultipleChoiceItem()
      .setTitle('Condição Operacional da UR')
      .setChoiceValues(['APTA PARA SOCORRO', 'RESTRITA / ATENÇÃO (Com alteração)'])
      .setRequired(true);
  form.addParagraphTextItem()
      .setTitle('Descrição de Alterações ou Materiais Faltantes')
      .setHelpText('Deixe em branco se estiver tudo conforme.');
  form.addTextItem()
      .setTitle('Comandante da Prontidão / Ciente (Nome ou Token)')
      .setRequired(true);

  Logger.log('UR - Link para EDITAR: ' + form.getEditUrl());
  Logger.log('UR - Link para RESPONDER: ' + form.getPublishedUrl());
}

function adicionarItensStatus(form, listaItens) {
  listaItens.forEach(item => {
    form.addMultipleChoiceItem()
        .setTitle(item)
        .setChoiceValues(['Conforme', 'Alterado / Incompleto', 'Não se aplica'])
        .setRequired(true);
  });
}