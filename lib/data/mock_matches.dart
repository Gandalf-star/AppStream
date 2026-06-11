import '../models/match_event.dart';

const mockMatches = <MatchEvent>[
  MatchEvent(
    id: 'cojedes-vs-portuguesa',
    databaseId: 1,
    title: 'Cojedes FC vs Portuguesa FC',
    localTeam: 'Cojedes FC',
    visitorTeam: 'Portuguesa FC',
    dateLabel: 'Hoy',
    timeLabel: '7:30 PM',
    competition: 'Liga FUTVE',
    status: MatchStatus.live,
    venue: 'Estadio Farid Richa',
    price: '\$5.00',
    youtubeUrl: '',
  ),
  MatchEvent(
    id: 'llaneros-vs-carabobo',
    databaseId: 2,
    title: 'Llaneros EF vs Carabobo FC',
    localTeam: 'Llaneros EF',
    visitorTeam: 'Carabobo FC',
    dateLabel: 'Mañana',
    timeLabel: '4:00 PM',
    competition: 'Liga FUTVE',
    status: MatchStatus.upcoming,
    venue: 'Estadio José Antonio Páez',
    price: '\$4.00',
    youtubeUrl: '',
  ),
  MatchEvent(
    id: 'atletico-venezuela-vs-yaracuyanos',
    databaseId: 3,
    title: 'Atlético Venezuela vs Yaracuyanos FC',
    localTeam: 'Atlético Venezuela',
    visitorTeam: 'Yaracuyanos FC',
    dateLabel: 'Viernes',
    timeLabel: '8:00 PM',
    competition: 'Copa Nacional',
    status: MatchStatus.upcoming,
    venue: 'Estadio Olímpico de la UCV',
    price: '\$6.00',
    youtubeUrl: '',
  ),
  MatchEvent(
    id: 'zamora-vs-monagas',
    databaseId: 4,
    title: 'Zamora FC vs Monagas SC',
    localTeam: 'Zamora FC',
    visitorTeam: 'Monagas SC',
    dateLabel: 'Sábado',
    timeLabel: '6:30 PM',
    competition: 'Liga FUTVE',
    status: MatchStatus.upcoming,
    venue: 'Estadio Agustín Tovar',
    price: '\$5.00',
    youtubeUrl: '',
  ),
];

MatchEvent? findMatchById(String id) {
  return mockMatches.cast<MatchEvent?>().firstWhere(
    (match) => match?.id == id,
    orElse: () => null,
  );
}
