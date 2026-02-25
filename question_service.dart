import 'dart:convert';
import 'dart:math';
import '../models/question.dart';

class QuestionService {
  static final QuestionService _instance = QuestionService._internal();
  factory QuestionService() => _instance;
  QuestionService._internal();

  List<Question> _allQuestions = [];
  bool _isLoaded = false;

  Future<void> loadQuestions() async {
    if (_isLoaded) return;
    
    // Gerçek uygulamada: JSON dosyasından yükle
    // final jsonString = await rootBundle.loadString('assets/questions/verkaufer_questions.json');
    // final List<dynamic> jsonData = json.decode(jsonString);
    // _allQuestions = jsonData.map((q) => Question.fromJson(q)).toList();
    
    // Şimdilik: hardcoded (50 soru aşağıda eklenecek)
    _allQuestions = _getDemoQuestions();
    _isLoaded = true;
  }

  List<Question> getAllQuestions() => _allQuestions;

  List<Question> getQuestionsByTag(String tag) {
    return _allQuestions.where((q) => q.tags.contains(tag)).toList();
  }

  List<Question> getQuestionsByDifficulty(int minDiff, int maxDiff) {
    return _allQuestions
        .where((q) => q.difficulty >= minDiff && q.difficulty <= maxDiff)
        .toList();
  }

  List<Question> getRandomQuestions(int count) {
    final shuffled = List<Question>.from(_allQuestions)..shuffle(Random());
    return shuffled.take(count).toList();
  }

  List<Question> getPlacementTestQuestions() {
    // Seviye testi için: karışık zorluk, dengeli konu dağılımı
    final questions = <Question>[];
    final tags = _getAllTags();
    
    for (final tag in tags) {
      final tagQuestions = getQuestionsByTag(tag);
      if (tagQuestions.isEmpty) continue;
      
      // Her konudan 3-4 soru: kolay, orta, zor
      final easy = tagQuestions.where((q) => q.difficulty <= 2).toList();
      final medium = tagQuestions.where((q) => q.difficulty == 3).toList();
      final hard = tagQuestions.where((q) => q.difficulty >= 4).toList();
      
      if (easy.isNotEmpty) questions.add(easy[Random().nextInt(easy.length)]);
      if (medium.isNotEmpty) questions.add(medium[Random().nextInt(medium.length)]);
      if (hard.isNotEmpty) questions.add(hard[Random().nextInt(hard.length)]);
    }
    
    questions.shuffle(Random());
    return questions.take(20).toList();
  }

  List<String> _getAllTags() {
    final tags = <String>{};
    for (final q in _allQuestions) {
      tags.addAll(q.tags);
    }
    return tags.toList();
  }

  List<String> getAllTags() => _getAllTags();

  // DEMO SORULAR (50 adet - IHK Verkäufer formatında)
  List<Question> _getDemoQuestions() {
    return [
      // VERKAUF (Satış)
      Question(
        id: 'v001',
        text: 'Ein Kunde fragt nach einer Produktberatung. Was ist der erste Schritt?',
        options: [
          'Direkt das teuerste Produkt empfehlen',
          'Bedarfsermittlung durch Fragen',
          'Alle Produktmerkmale aufzählen',
          'Zum Kauf drängen',
        ],
        correctAnswers: [1],
        explanation: 'Bedarfsermittlung ist der Kern der Verkaufsberatung. Erst verstehen, dann empfehlen.',
        tags: ['Verkauf', 'Kundenkommunikation'],
        difficulty: 2,
        type: QuestionType.singleChoice,
      ),
      
      Question(
        id: 'v002',
        text: 'Welche Aussagen zur Kundenbeziehung sind richtig?',
        options: [
          'Stammkunden sind wertvoller als Neukunden',
          'Kundenbindung senkt Marketingkosten',
          'Reklamationen schaden immer dem Image',
          'Persönliche Ansprache stärkt die Bindung',
        ],
        correctAnswers: [0, 1, 3],
        explanation: 'Reklamationen bieten Chancen zur Imageverbesserung, wenn gut gelöst.',
        tags: ['Verkauf', 'Kundenbindung'],
        difficulty: 3,
        type: QuestionType.multiChoice,
        trapTag: 'Reklamation negativ bewerten',
      ),

      Question(
        id: 'v003',
        text: 'Im Verkaufsgespräch erwähnt der Kunde, dass er "noch überlegen" will. Wie reagieren Sie?',
        options: [
          'Sofort nachfassen: "Was hält Sie ab?"',
          'Termin für Rückruf vereinbaren',
          'Rabatt anbieten um Abschluss zu forcieren',
          'Offene Fragen nach Bedenken stellen',
        ],
        correctAnswers: [3],
        explanation: 'Offene Fragen helfen, echte Einwände zu identifizieren. Nachfassen ist wichtig, aber erst nach Klärung.',
        tags: ['Verkauf', 'Einwandbehandlung'],
        difficulty: 3,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'v004',
        text: 'Upselling bedeutet:',
        options: [
          'Dem Kunden teurere Alternativen anbieten',
          'Zusatzprodukte verkaufen',
          'Rabatte gewähren',
          'Online-Verkauf',
        ],
        correctAnswers: [0],
        explanation: 'Upselling = höherwertiges Produkt. Cross-Selling = Zusatzprodukte.',
        tags: ['Verkauf', 'Verkaufstechniken'],
        difficulty: 1,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'v005',
        text: 'Welche Fragen sind "offene Fragen"?',
        options: [
          'Möchten Sie das Produkt in Blau?',
          'Was ist Ihnen bei einem Smartphone wichtig?',
          'Wie nutzen Sie das Gerät im Alltag?',
          'Haben Sie bereits ein Budget festgelegt?',
        ],
        correctAnswers: [1, 2],
        explanation: 'Offene Fragen können nicht mit Ja/Nein beantwortet werden (W-Fragen).',
        tags: ['Verkauf', 'Fragetechniken'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      // WARENKUNDE (Produktwissen)
      Question(
        id: 'w001',
        text: 'Was bedeutet die Energieeffizienzklasse A+++ bei Haushaltsgeräten?',
        options: [
          'Höchster Energieverbrauch',
          'Niedrigster Energieverbrauch',
          'Mittlerer Verbrauch',
          'Nur für gewerbliche Nutzung',
        ],
        correctAnswers: [1],
        explanation: 'A+++ ist die beste Effizienzklasse (niedrigster Verbrauch). Neue Skala: A-G.',
        tags: ['Warenkunde', 'Produktmerkmale'],
        difficulty: 1,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'w002',
        text: 'Ein Kunde fragt nach "Fair Trade"-Produkten. Was können Sie nennen?',
        options: [
          'Garantiert existenzsichernde Preise für Produzenten',
          'Verbot von Kinderarbeit',
          'Immer 50% günstiger als normale Ware',
          'Förderung nachhaltiger Anbaumethoden',
        ],
        correctAnswers: [0, 1, 3],
        explanation: 'Fair Trade ist oft teurer, nicht günstiger. Fokus: faire Bedingungen.',
        tags: ['Warenkunde', 'Nachhaltigkeit'],
        difficulty: 2,
        type: QuestionType.multiChoice,
        trapTag: 'Preis verwechseln',
      ),

      Question(
        id: 'w003',
        text: 'Was ist ein "Mindesthaltbarkeitsdatum" (MHD)?',
        options: [
          'Danach ist das Produkt giftig',
          'Herstellergarantie für Qualität bis zu diesem Datum',
          'Gesetzliches Verkaufsverbot danach',
          'Nur Empfehlung, danach noch genießbar',
        ],
        correctAnswers: [1, 3],
        explanation: 'MHD ≠ Verfallsdatum. Produkt kann danach noch gut sein (Sensorik prüfen).',
        tags: ['Warenkunde', 'Lebensmittel'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'w004',
        text: 'Welche Aussage zu Bio-Siegeln ist korrekt?',
        options: [
          'EU-Bio-Siegel erlaubt keine Pestizide',
          'Demeter hat strengere Kriterien als EU-Bio',
          'Bio bedeutet automatisch regional',
          'Alle Bio-Siegel sind identisch',
        ],
        correctAnswers: [1],
        explanation: 'Demeter > EU-Bio in Anforderungen. EU-Bio erlaubt einige Pestizide. Regional ≠ Bio.',
        tags: ['Warenkunde', 'Bio-Qualität'],
        difficulty: 3,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'w005',
        text: 'Was bedeutet "Gewährleistung" beim Warenkauf?',
        options: [
          'Kostenpflichtige Zusatzleistung',
          'Gesetzlicher Anspruch (2 Jahre)',
          'Nur bei defekten Waren',
          'Verkäufer haftet für Mängel',
        ],
        correctAnswers: [1, 3],
        explanation: 'Gewährleistung = gesetzlich, kostenlos, 2 Jahre. Garantie = freiwillig.',
        tags: ['Warenkunde', 'Kundenrechte'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      // KALKULATION (Preisberechnung)
      Question(
        id: 'k001',
        text: 'Ein Produkt kostet im Einkauf 50 €. Der Handelszuschlag beträgt 60%. Wie hoch ist der Verkaufspreis (netto)?',
        options: ['80 €', '110 €', '130 €', '30 €'],
        correctAnswers: [0],
        explanation: '50 € + (50 € × 0,6) = 50 € + 30 € = 80 €',
        tags: ['Kalkulation', 'Zuschlag'],
        difficulty: 2,
        type: QuestionType.singleChoice,
        trapTag: 'Prozentrechnung',
      ),

      Question(
        id: 'k002',
        text: 'Verkaufspreis (netto): 200 €. MwSt. 19%. Wie hoch ist der Bruttopreis?',
        options: ['219 €', '238 €', '181 €', '200 €'],
        correctAnswers: [1],
        explanation: '200 € × 1,19 = 238 €',
        tags: ['Kalkulation', 'MwSt'],
        difficulty: 1,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'k003',
        text: 'Welche Kosten gehören zum Bezugspreis?',
        options: [
          'Listeneinkaufspreis',
          'Rabatte',
          'Transportkosten',
          'Verpackung',
        ],
        correctAnswers: [0, 2, 3],
        explanation: 'Bezugspreis = Listeneinkaufspreis - Rabatte + Bezugskosten (Transport, Verpackung).',
        tags: ['Kalkulation', 'Bezugspreis'],
        difficulty: 3,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'k004',
        text: 'Was ist der Unterschied zwischen Handelsspanne und Handelszuschlag?',
        options: [
          'Spanne = % vom Verkaufspreis, Zuschlag = % vom Einkaufspreis',
          'Beides ist identisch',
          'Spanne ist immer höher als Zuschlag',
          'Zuschlag wird auf Bruttopreis berechnet',
        ],
        correctAnswers: [0],
        explanation: 'Spanne: Bezug auf VK. Zuschlag: Bezug auf EK. Bei gleichem € ist Spanne < Zuschlag in %.',
        tags: ['Kalkulation', 'Spanne-Zuschlag'],
        difficulty: 4,
        type: QuestionType.singleChoice,
        trapTag: 'Spanne/Zuschlag verwechseln',
      ),

      Question(
        id: 'k005',
        text: 'Bruttopreis 119 €, MwSt. 19%. Wie hoch ist der Nettopreis?',
        options: ['100 €', '101,68 €', '95,20 €', '140 €'],
        correctAnswers: [0],
        explanation: '119 € / 1,19 = 100 €',
        tags: ['Kalkulation', 'MwSt'],
        difficulty: 2,
        type: QuestionType.singleChoice,
      ),

      // RECHT & SICHERHEIT
      Question(
        id: 'r001',
        text: 'Wann liegt ein rechtsgültiger Kaufvertrag vor?',
        options: [
          'Nur wenn schriftlich abgeschlossen',
          'Angebot + Annahme (auch mündlich)',
          'Erst nach Bezahlung',
          'Erst nach Warenübergabe',
        ],
        correctAnswers: [1],
        explanation: 'Kaufvertrag = Angebot + Annahme. Form: grundsätzlich formfrei (auch mündlich).',
        tags: ['Recht', 'Kaufvertrag'],
        difficulty: 2,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'r002',
        text: 'Welche Aussagen zum Widerrufsrecht (Online-Handel) sind korrekt?',
        options: [
          'Gilt bei Fernabsatzverträgen (14 Tage)',
          'Kunde muss keinen Grund angeben',
          'Bei allen Produkten anwendbar',
          'Rücksende kosten trägt immer der Verkäufer',
        ],
        correctAnswers: [0, 1],
        explanation: 'Ausnahmen: verderbliche Waren, entsiegelte Hygieneartikel. Rücksendekosten: nur wenn Verkäufer es anbietet.',
        tags: ['Recht', 'Widerrufsrecht'],
        difficulty: 3,
        type: QuestionType.multiChoice,
        trapTag: 'Ausnahmen vergessen',
      ),

      Question(
        id: 'r003',
        text: 'Was ist die "Prospekthaftung"?',
        options: [
          'Händler haftet für Angaben in Werbung/Katalog',
          'Nur bei schriftlicher Garantie',
          'Gilt nicht bei Sonderangeboten',
          'Kunde muss Prospekt vorlegen',
        ],
        correctAnswers: [0],
        explanation: 'Prospekthaftung = Bindung an beworbene Eigenschaften. Kunde muss Prospekt nicht vorlegen.',
        tags: ['Recht', 'Werbung'],
        difficulty: 3,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'r004',
        text: 'Ein Kunde rutscht im Laden aus. Wer haftet?',
        options: [
          'Kunde selbst (Eigenverantwortung)',
          'Ladeninhaber (Verkehrssicherungspflicht)',
          'Niemand, war ein Unfall',
          'Nur bei grober Fahrlässigkeit des Inhabers',
        ],
        correctAnswers: [1],
        explanation: 'Verkehrssicherungspflicht: Händler muss Gefahren beseitigen (Nässe, Stolperfallen).',
        tags: ['Recht', 'Ladensicherheit'],
        difficulty: 2,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'r005',
        text: 'Was gehört zum Datenschutz im Verkauf?',
        options: [
          'Kundendaten nicht ohne Einwilligung weitergeben',
          'DSGVO-konform speichern',
          'Kundenlisten öffentlich aushängen',
          'Daten nach Zweckerfüllung löschen',
        ],
        correctAnswers: [0, 1, 3],
        explanation: 'DSGVO: Einwilligung, Zweckbindung, Löschpflicht. Öffentliches Aushängen ist Verstoß.',
        tags: ['Recht', 'Datenschutz'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      // WISO (Wirtschafts- und Sozialkunde)
      Question(
        id: 'ws001',
        text: 'Was ist das Bruttoinlandsprodukt (BIP)?',
        options: [
          'Summe aller im Inland produzierten Güter/Dienstleistungen',
          'Nur Exporte eines Landes',
          'Privates Einkommen der Bürger',
          'Staatsverschuldung',
        ],
        correctAnswers: [0],
        explanation: 'BIP = Wert aller Güter/Dienstleistungen innerhalb eines Jahres im Inland.',
        tags: ['WISO', 'Volkswirtschaft'],
        difficulty: 2,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'ws002',
        text: 'Welche Aufgaben hat die Gewerkschaft?',
        options: [
          'Interessenvertretung der Arbeitnehmer',
          'Tarifverhandlungen führen',
          'Betriebe leiten',
          'Streiks organisieren',
        ],
        correctAnswers: [0, 1, 3],
        explanation: 'Gewerkschaften vertreten AN-Interessen, verhandeln Tarife, organisieren Streiks. Betriebsleitung ist AG-Sache.',
        tags: ['WISO', 'Arbeitnehmervertretung'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'ws003',
        text: 'Was bedeutet "Inflation"?',
        options: [
          'Preise steigen, Kaufkraft sinkt',
          'Preise sinken, Kaufkraft steigt',
          'Wirtschaftswachstum',
          'Arbeitslosigkeit',
        ],
        correctAnswers: [0],
        explanation: 'Inflation = allgemeiner Preisanstieg → Geld verliert an Wert.',
        tags: ['WISO', 'Wirtschaft'],
        difficulty: 1,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'ws004',
        text: 'Welche Sozialversicherungen zahlt ein Arbeitnehmer in Deutschland?',
        options: [
          'Krankenversicherung',
          'Rentenversicherung',
          'Haftpflichtversicherung',
          'Arbeitslosenversicherung',
        ],
        correctAnswers: [0, 1, 3],
        explanation: 'Pflicht-SV: Kranken-, Renten-, Arbeitslosen-, Pflegeversicherung. Haftpflicht ist privat.',
        tags: ['WISO', 'Sozialversicherung'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'ws005',
        text: 'Was ist der Mindestlohn?',
        options: [
          'Gesetzlich festgelegtes Mindesteinkommen pro Stunde',
          'Gilt nur für Vollzeit',
          'Arbeitgeber können davon abweichen',
          'Gilt für alle Branchen',
        ],
        correctAnswers: [0],
        explanation: 'Mindestlohn gilt pro Stunde, auch für Teilzeit. Ausnahmen: Praktika unter 3 Monate, Azubis.',
        tags: ['WISO', 'Arbeitsrecht'],
        difficulty: 2,
        type: QuestionType.singleChoice,
      ),

      // ZUSÄTZLICHE VERKAUF-FRAGEN
      Question(
        id: 'v006',
        text: 'Was ist aktives Zuhören im Verkaufsgespräch?',
        options: [
          'Kunde nur reden lassen',
          'Verständnisfragen stellen und zusammenfassen',
          'Eigene Meinung direkt äußern',
          'Blickkontakt halten',
        ],
        correctAnswers: [1, 3],
        explanation: 'Aktives Zuhören: Aufmerksam sein, paraphrasieren, nachfragen.',
        tags: ['Verkauf', 'Kommunikation'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'v007',
        text: 'Ein Kunde reklamiert ein defektes Produkt. Wie reagieren Sie?',
        options: [
          'Schuld abstreiten',
          'Entschuldigen und Lösung anbieten',
          'Kunde auf Garantie verweisen',
          'Problem ernst nehmen',
        ],
        correctAnswers: [1, 3],
        explanation: 'Reklamation ist Chance: Zuhören, entschuldigen, Lösung finden.',
        tags: ['Verkauf', 'Reklamation'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'v008',
        text: 'Was bedeutet "AIDA-Modell" im Verkauf?',
        options: [
          'Attention - Interest - Desire - Action',
          'Immer günstigste Preise',
          'Verkaufsphasen-Modell',
          'Nur für Online-Marketing',
        ],
        correctAnswers: [0, 2],
        explanation: 'AIDA: Aufmerksamkeit → Interesse → Wunsch → Handlung. Klassisches Verkaufsmodell.',
        tags: ['Verkauf', 'Verkaufsmodelle'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'v009',
        text: 'Welche Körpersprache wirkt im Verkaufsgespräch positiv?',
        options: [
          'Verschränkte Arme',
          'Offene Körperhaltung',
          'Blickkontakt',
          'Lächeln',
        ],
        correctAnswers: [1, 2, 3],
        explanation: 'Verschränkte Arme = Ablehnung. Offen, Blickkontakt, Lächeln = Vertrauen.',
        tags: ['Verkauf', 'Körpersprache'],
        difficulty: 1,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'v010',
        text: 'Was ist Cross-Selling?',
        options: [
          'Verkauf zusätzlicher Produkte',
          'Verkauf teurerer Produkte',
          'Beispiel: Handy + Hülle',
          'Rabatte gewähren',
        ],
        correctAnswers: [0, 2],
        explanation: 'Cross-Selling = Zusatzprodukte. Upselling = teurere Alternative.',
        tags: ['Verkauf', 'Verkaufstechniken'],
        difficulty: 1,
        type: QuestionType.multiChoice,
      ),

      // ZUSÄTZLICHE WARENKUNDE
      Question(
        id: 'w006',
        text: 'Was bedeutet "CE-Kennzeichnung"?',
        options: [
          'Produkt erfüllt EU-Sicherheitsstandards',
          'Hergestellt in Europa',
          'Umweltfreundlich',
          'Pflicht für viele Produkte',
        ],
        correctAnswers: [0, 3],
        explanation: 'CE = Conformité Européenne. Sicherheits-/Gesundheitsanforderungen erfüllt.',
        tags: ['Warenkunde', 'Produktkennzeichnung'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'w007',
        text: 'Was ist der Unterschied zwischen Garantie und Gewährleistung?',
        options: [
          'Garantie ist freiwillig vom Hersteller',
          'Gewährleistung ist gesetzlich (2 Jahre)',
          'Beides ist identisch',
          'Garantie kann länger als Gewährleistung sein',
        ],
        correctAnswers: [0, 1, 3],
        explanation: 'Gewährleistung = Pflicht (2 J). Garantie = freiwillig (z.B. 3 Jahre).',
        tags: ['Warenkunde', 'Gewährleistung'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'w008',
        text: 'Was bedeutet "FSC-Siegel" bei Papier/Holz?',
        options: [
          'Nachhaltige Forstwirtschaft',
          'Recycling-Material',
          'Fair Trade',
          'Umweltzertifikat',
        ],
        correctAnswers: [0, 3],
        explanation: 'FSC = Forest Stewardship Council. Nachhaltige Waldwirtschaft.',
        tags: ['Warenkunde', 'Nachhaltigkeit'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'w009',
        text: 'Ein Kunde fragt nach "veganen" Produkten. Was ist zu beachten?',
        options: [
          'Keine tierischen Inhaltsstoffe',
          'Auch keine Tierversuche',
          'Automatisch Bio',
          'V-Label als Kennzeichnung',
        ],
        correctAnswers: [0, 3],
        explanation: 'Vegan ≠ Bio. Fokus: keine Tierprodukte. Tierversuche bei Kosmetik relevant.',
        tags: ['Warenkunde', 'Produktmerkmale'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'w010',
        text: 'Was ist eine "Pfandpflicht"?',
        options: [
          'Gilt für Einweg- und Mehrwegflaschen',
          'Kunde zahlt Pfand beim Kauf',
          'Rückgabe nur im gleichen Geschäft',
          'Pfand wird bei Rückgabe erstattet',
        ],
        correctAnswers: [0, 1, 3],
        explanation: 'Einwegpfand: 25 Cent. Mehrweg: 8-15 Cent. Rückgabe meist überall möglich.',
        tags: ['Warenkunde', 'Pfandsystem'],
        difficulty: 1,
        type: QuestionType.multiChoice,
      ),

      // ZUSÄTZLICHE KALKULATION
      Question(
        id: 'k006',
        text: 'Bezugspreis: 80 €, Handelsspanne: 40%. Wie hoch ist der Verkaufspreis (netto)?',
        options: ['112 €', '120 €', '133,33 €', '48 €'],
        correctAnswers: [2],
        explanation: 'Spanne 40% vom VK → VK = 80 / (1 - 0,4) = 133,33 €',
        tags: ['Kalkulation', 'Handelsspanne'],
        difficulty: 4,
        type: QuestionType.singleChoice,
        trapTag: 'Spanne-Berechnung',
      ),

      Question(
        id: 'k007',
        text: 'Ein Produkt kostet 100 € (netto). Nach 20% Rabatt, wie viel zahlt der Kunde?',
        options: ['80 €', '120 €', '95,20 €', '100 €'],
        correctAnswers: [0],
        explanation: '100 € - (100 € × 0,2) = 80 €',
        tags: ['Kalkulation', 'Rabatt'],
        difficulty: 1,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'k008',
        text: 'Was gehört zu den Gemeinkosten eines Handelsbetriebs?',
        options: [
          'Miete',
          'Wareneinsatz',
          'Personalkosten',
          'Strom/Heizung',
        ],
        correctAnswers: [0, 2, 3],
        explanation: 'Gemeinkosten: nicht direkt der Ware zuordenbar. Wareneinsatz = Einzelkosten.',
        tags: ['Kalkulation', 'Kostenarten'],
        difficulty: 3,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'k009',
        text: 'Verkaufspreis 238 € (brutto), MwSt. 19%. Wie hoch ist die MwSt. in €?',
        options: ['38 €', '45,22 €', '200 €', '19 €'],
        correctAnswers: [0],
        explanation: '238 € / 1,19 = 200 € (netto). MwSt. = 238 € - 200 € = 38 €',
        tags: ['Kalkulation', 'MwSt'],
        difficulty: 2,
        type: QuestionType.singleChoice,
      ),

      Question(
        id: 'k010',
        text: 'Was ist der "Break-Even-Point"?',
        options: [
          'Gewinnschwelle',
          'Punkt wo Umsatz = Kosten',
          'Maximaler Gewinn',
          'Verlustzone',
        ],
        correctAnswers: [0, 1],
        explanation: 'Break-Even: ab hier wird Gewinn erzielt (Umsatz deckt Kosten).',
        tags: ['Kalkulation', 'Wirtschaft'],
        difficulty: 3,
        type: QuestionType.multiChoice,
      ),

      // ZUSÄTZLICHE RECHT & SICHERHEIT
      Question(
        id: 'r006',
        text: 'Was ist die "Beweislastumkehr"?',
        options: [
          'Erste 6 Monate nach Kauf: Verkäufer muss beweisen dass Ware OK war',
          'Gilt bei Gewährleistung',
          'Kunde muss immer beweisen',
          'Danach: Kunde muss Mangel beweisen',
        ],
        correctAnswers: [0, 1, 3],
        explanation: 'Erste 6 Monate: Verkäufer in Beweispflicht. Danach: Kunde.',
        tags: ['Recht', 'Gewährleistung'],
        difficulty: 3,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'r007',
        text: 'Was ist ein "AGB" (Allgemeine Geschäftsbedingungen)?',
        options: [
          'Vorformulierte Vertragsbedingungen',
          'Muss vom Kunden akzeptiert werden',
          'Ersetzt gesetzliche Regelungen vollständig',
          'Kann unwirksame Klauseln enthalten',
        ],
        correctAnswers: [0, 1, 3],
        explanation: 'AGB ergänzt Gesetz, ersetzt es nicht. Unwirksame Klauseln sind nichtig.',
        tags: ['Recht', 'Vertragsrecht'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'r008',
        text: 'Wann ist ein Vertrag "nichtig"?',
        options: [
          'Bei Verstoß gegen gesetzliches Verbot',
          'Bei Sittenwidrigkeit',
          'Bei Formfehler',
          'Wenn eine Partei minderjährig ist ohne Zustimmung',
        ],
        correctAnswers: [0, 1, 3],
        explanation: 'Nichtig = von Anfang an unwirksam. Formfehler macht oft anfechtbar, nicht nichtig.',
        tags: ['Recht', 'Vertragsrecht'],
        difficulty: 4,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'r009',
        text: 'Was ist "Ladenschlussgesetz"?',
        options: [
          'Regelt Öffnungszeiten im Einzelhandel',
          'Ist bundesweit einheitlich',
          'Ländersache',
          'Sonn- und Feiertagsregelung',
        ],
        correctAnswers: [0, 2, 3],
        explanation: 'Seit 2006 Ländersache. Regelt Öffnungszeiten, Sonn-/Feiertagsschutz.',
        tags: ['Recht', 'Ladenschluss'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'r010',
        text: 'Was bedeutet "Impressumspflicht"?',
        options: [
          'Gilt für Websites und Onlineshops',
          'Muss Anbieterinfo enthalten',
          'Nur für große Unternehmen',
          'Datenschutzerklärung ist Teil davon',
        ],
        correctAnswers: [0, 1],
        explanation: 'Impressum: Name, Adresse, Kontakt. Datenschutz ist separate Pflicht.',
        tags: ['Recht', 'Online-Handel'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      // ZUSÄTZLICHE WISO
      Question(
        id: 'ws006',
        text: 'Was ist der "Betriebsrat"?',
        options: [
          'Vertretung der Arbeitnehmer im Betrieb',
          'Nur in Großunternehmen',
          'Mitbestimmung bei Sozialangelegenheiten',
          'Leitet den Betrieb',
        ],
        correctAnswers: [0, 2],
        explanation: 'Betriebsrat: ab 5 AN möglich. Mitbestimmung, aber keine Betriebsleitung.',
        tags: ['WISO', 'Arbeitnehmervertretung'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'ws007',
        text: 'Was ist "Tarifautonomie"?',
        options: [
          'Staat legt Löhne fest',
          'AG und Gewerkschaften verhandeln frei',
          'Schutz der Tarifverhandlungen im Grundgesetz',
          'Gilt nicht für alle Branchen',
        ],
        correctAnswers: [1, 2],
        explanation: 'Tarifautonomie = freie Verhandlung ohne staatlichen Eingriff (Art. 9 GG).',
        tags: ['WISO', 'Tarifrecht'],
        difficulty: 3,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'ws008',
        text: 'Was ist "Schwarzarbeit"?',
        options: [
          'Arbeit ohne Anmeldung/Steuern',
          'Legal aber unmoralisch',
          'Strafbar',
          'Bußgeld möglich',
        ],
        correctAnswers: [0, 2, 3],
        explanation: 'Schwarzarbeit ist illegal (Steuerhinterziehung, Sozialversicherungsbetrug).',
        tags: ['WISO', 'Arbeitsrecht'],
        difficulty: 1,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'ws009',
        text: 'Was bedeutet "Kurzarbeit"?',
        options: [
          'Arbeitszeit wird reduziert',
          'Kurzarbeitergeld gleicht Lohnausfall aus',
          'Zahlt die Arbeitsagentur',
          'Führt automatisch zu Kündigung',
        ],
        correctAnswers: [0, 1, 2],
        explanation: 'Kurzarbeit soll Arbeitsplätze sichern. Keine Kündigung, temporäre Maßnahme.',
        tags: ['WISO', 'Arbeitsrecht'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),

      Question(
        id: 'ws010',
        text: 'Was ist die "Probezeit"?',
        options: [
          'Maximal 6 Monate',
          'Verkürzte Kündigungsfrist (2 Wochen)',
          'Beide Seiten können einfacher kündigen',
          'Ist immer Pflicht',
        ],
        correctAnswers: [0, 1, 2],
        explanation: 'Probezeit max. 6 Monate. Kündigung: 2 Wochen. Ist optional im Vertrag.',
        tags: ['WISO', 'Arbeitsvertrag'],
        difficulty: 2,
        type: QuestionType.multiChoice,
      ),
    ];
  }
}
