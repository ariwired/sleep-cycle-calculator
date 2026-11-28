// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Calculadora de Ciclos de Sono';

  @override
  String get homeTitle => 'Ciclos de Sono';

  @override
  String get modeWakeUp => 'Quando acordar?';

  @override
  String get modeBedtime => 'Quando dormir?';

  @override
  String get bedtimeLabel => 'Vou deitar às';

  @override
  String get wakeTimeLabel => 'Preciso acordar às';

  @override
  String get now => 'Agora';

  @override
  String get change => 'Alterar';

  @override
  String get tirednessLabel => 'Quão cansado(a) você está?';

  @override
  String get tirednessExhausted => 'Exausto';

  @override
  String get tirednessTired => 'Cansado';

  @override
  String get tirednessNormal => 'Normal';

  @override
  String get tirednessNotSleepy => 'Sem sono';

  @override
  String fallAsleepMinutes(int minutes) {
    return '~$minutes min para adormecer';
  }

  @override
  String get exhaustedHint =>
      'Adormecer em menos de 8 minutos é um sinal comum de privação de sono. Tente priorizar uma noite completa hoje.';

  @override
  String get wakeBeforeToggle => 'Acordar antes de…';

  @override
  String get wakeBeforeLabel => 'Horário máximo para acordar';

  @override
  String get calculate => 'Calcular';

  @override
  String get resultsWakeTitle => 'Acorde às';

  @override
  String get resultsBedTitle => 'Deite às';

  @override
  String resultsWakeSubtitle(String time, String asleep) {
    return 'Deitando às $time e adormecendo por volta de $asleep.';
  }

  @override
  String resultsBedSubtitle(String time, int minutes) {
    return 'Para acordar às $time. Os horários já incluem ~$minutes min para adormecer.';
  }

  @override
  String resultsWindow(String time) {
    return 'Somente opções antes de $time.';
  }

  @override
  String cycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ciclos',
      one: '1 ciclo',
    );
    return '$_temp0';
  }

  @override
  String hoursOfSleep(String duration) {
    return '$duration de sono';
  }

  @override
  String get qualityIdeal => 'Ideal';

  @override
  String get qualityAcceptable => 'Abaixo do recomendado';

  @override
  String get qualityPoor => 'Muito curto';

  @override
  String get bestOption => 'Melhor opção';

  @override
  String get nextDay => '+1 dia';

  @override
  String noOptionsWindow(String time) {
    return 'Nenhum ciclo completo cabe antes de $time.';
  }

  @override
  String get noOptionsBedtime =>
      'Todos os horários de deitar para esse despertar já passaram.';

  @override
  String get noOptionsHint =>
      'Tente um horário mais tarde ou ajuste o nível de cansaço.';

  @override
  String get setAlarm => 'Criar alarme';

  @override
  String get alarmMessage => 'Acordar — fim do ciclo de sono';

  @override
  String get alarmError => 'Não foi possível abrir o app de relógio.';

  @override
  String get legendTitle =>
      'Baseado nas ≥ 7 h de sono recomendadas para adultos (AASM).';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsCycleLength => 'Duração do ciclo de sono';

  @override
  String get settingsCycleLengthHelp =>
      'A média é de 90 minutos, mas os ciclos variam de pessoa para pessoa (cerca de 80–120 min).';

  @override
  String minutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsDefaultTiredness => 'Cansaço padrão';

  @override
  String get settingsTimeFormat => 'Formato de hora';

  @override
  String get timeFormatSystem => 'Sistema';

  @override
  String get timeFormat24 => '24 h';

  @override
  String get timeFormat12 => '12 h';

  @override
  String get settingsReset => 'Restaurar padrões';

  @override
  String get aboutTitle => 'Como funciona';

  @override
  String get aboutHowTitle => 'O cálculo';

  @override
  String get aboutHowBody =>
      'Durante a noite o cérebro passa por sono leve (N1, N2), sono profundo (N3) e sono REM. Um ciclo completo dura em média 90 minutos, e uma noite típica tem de 4 a 6 ciclos.\n\nAcordar de repente durante o sono profundo causa mais sonolência (inércia do sono) do que acordar no sono leve. No fim de um ciclo o sono está mais leve, por isso o app sugere horários que coincidem com o fim de ciclos completos.\n\nO app soma o tempo estimado para adormecer (5–30 min, conforme o seu cansaço) e depois adiciona ciclos completos.';

  @override
  String get aboutColorsTitle => 'O que as cores significam';

  @override
  String get aboutColorsIdeal =>
      '7 horas ou mais — atende à recomendação para adultos.';

  @override
  String get aboutColorsAcceptable =>
      'De 6 a 7 horas — ok de vez em quando, mas não como hábito.';

  @override
  String get aboutColorsPoor =>
      'Menos de 6 horas — dormir tão pouco com frequência está associado a riscos à saúde.';

  @override
  String get aboutLimitsTitle => 'Limitações';

  @override
  String get aboutLimitsBody =>
      '90 minutos é uma média: o primeiro ciclo costuma ser mais curto (70–100 min) e os seguintes mais longos (90–120 min). A necessidade de sono também varia com idade, genética e saúde. Este app é uma estimativa educacional, não um dispositivo médico. Se você tem dificuldade persistente para dormir, procure um profissional de saúde.';

  @override
  String get aboutSourcesTitle => 'Fontes';

  @override
  String get linkCopied => 'Link copiado';

  @override
  String aboutVersion(String version) {
    return 'Versão $version · Licença MIT';
  }
}
