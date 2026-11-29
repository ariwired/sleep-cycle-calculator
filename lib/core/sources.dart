/// Scientific references shown on the "How it works" screen.
class Source {
  const Source(this.title, this.publisher, this.url);

  final String title;
  final String publisher;
  final String url;
}

const appVersion = '1.0.0';

const sources = <Source>[
  Source(
    'Physiology, Sleep Stages',
    'StatPearls — NCBI Bookshelf',
    'https://www.ncbi.nlm.nih.gov/books/NBK526132/',
  ),
  Source(
    'Recommended Amount of Sleep for a Healthy Adult (AASM/SRS consensus)',
    'SLEEP / J Clin Sleep Med, 2015',
    'https://pmc.ncbi.nlm.nih.gov/articles/PMC4434546/',
  ),
  Source(
    'Seven or more hours of sleep per night: a health necessity for adults',
    'American Academy of Sleep Medicine',
    'https://aasm.org/seven-or-more-hours-of-sleep-per-night-a-health-necessity-for-adults/',
  ),
  Source(
    'Sleep inertia',
    'Sleep Medicine Reviews (PubMed 12531174)',
    'https://pubmed.ncbi.nlm.nih.gov/12531174/',
  ),
  Source(
    'Sleep inertia: current insights',
    'Nature and Science of Sleep (PMC6710480)',
    'https://pmc.ncbi.nlm.nih.gov/articles/PMC6710480',
  ),
  Source(
    'Normal multiple sleep latency test values in adults: a meta-analysis',
    'Sleep Medicine, 2023 (PubMed 37442016)',
    'https://pubmed.ncbi.nlm.nih.gov/37442016/',
  ),
  Source(
    'Stages of Sleep',
    'Sleep Foundation',
    'https://www.sleepfoundation.org/stages-of-sleep',
  ),
  Source(
    'Sleep Latency',
    'Sleep Foundation',
    'https://www.sleepfoundation.org/sleep-latency',
  ),
];
