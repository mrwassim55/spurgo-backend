class ModelGenerationSpec {
  final int startYear;
  final int endYear;
  final List<String> engines;

  const ModelGenerationSpec({
    required this.startYear,
    required this.endYear,
    required this.engines,
  });
}

String _cleanKey(String input) {
  return input.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
}

final Map<String, Map<String, List<ModelGenerationSpec>>> vehicleSpecsDatabase = {
  'ford': {
    'f150': [
      ModelGenerationSpec(startYear: 1975, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'mustang': [
      ModelGenerationSpec(startYear: 1964, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'explorer': [
      ModelGenerationSpec(startYear: 1990, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'escape': [
      ModelGenerationSpec(startYear: 2000, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'edge': [
      ModelGenerationSpec(startYear: 2006, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ranger': [
      ModelGenerationSpec(startYear: 1982, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'bronco': [
      ModelGenerationSpec(startYear: 1966, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fusion': [
      ModelGenerationSpec(startYear: 2005, endYear: 2020, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'focus': [
      ModelGenerationSpec(startYear: 1998, endYear: 2018, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'taurus': [
      ModelGenerationSpec(startYear: 1985, endYear: 2019, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'expedition': [
      ModelGenerationSpec(startYear: 1996, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fiesta': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ecosport': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mustangmache': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'territory': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'transit': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'superduty': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mondeo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'chevrolet': {
    'silverado': [
      ModelGenerationSpec(startYear: 1998, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'malibu': [
      ModelGenerationSpec(startYear: 1964, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'equinox': [
      ModelGenerationSpec(startYear: 2004, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'traverse': [
      ModelGenerationSpec(startYear: 2008, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'camaro': [
      ModelGenerationSpec(startYear: 1966, endYear: 2024, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tahoe': [
      ModelGenerationSpec(startYear: 1994, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'suburban': [
      ModelGenerationSpec(startYear: 1934, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'impala': [
      ModelGenerationSpec(startYear: 1958, endYear: 2020, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cruze': [
      ModelGenerationSpec(startYear: 2008, endYear: 2019, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'blazer': [
      ModelGenerationSpec(startYear: 1969, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'corvette': [
      ModelGenerationSpec(startYear: 1953, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'captiva': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'spark': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'trailblazer': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'bolt': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'trax': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'colorado': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'spin': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'groove': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'chrysler': {
    '300': [
      ModelGenerationSpec(startYear: 1998, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'pacifica': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'voyager': [
      ModelGenerationSpec(startYear: 2019, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'towncountry': [
      ModelGenerationSpec(startYear: 1990, endYear: 2016, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ptcruiser': [
      ModelGenerationSpec(startYear: 2000, endYear: 2010, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sebring': [
      ModelGenerationSpec(startYear: 1995, endYear: 2010, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'aspen': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'dodge': {
    'charger': [
      ModelGenerationSpec(startYear: 1966, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'challenger': [
      ModelGenerationSpec(startYear: 1970, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'durango': [
      ModelGenerationSpec(startYear: 1997, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'journey': [
      ModelGenerationSpec(startYear: 2008, endYear: 2020, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'grandcaravan': [
      ModelGenerationSpec(startYear: 1984, endYear: 2020, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'dart': [
      ModelGenerationSpec(startYear: 2012, endYear: 2016, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'neon': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ram': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'hornet': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'jeep': {
    'wrangler': [
      ModelGenerationSpec(startYear: 1986, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'grandcherokee': [
      ModelGenerationSpec(startYear: 1992, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cherokee': [
      ModelGenerationSpec(startYear: 1974, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'compass': [
      ModelGenerationSpec(startYear: 2006, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'renegade': [
      ModelGenerationSpec(startYear: 2014, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gladiator': [
      ModelGenerationSpec(startYear: 2019, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'patriot': [
      ModelGenerationSpec(startYear: 2006, endYear: 2016, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'grandwagoneer': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'avenger': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'ram': {
    '1500': [
      ModelGenerationSpec(startYear: 2009, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '2500': [
      ModelGenerationSpec(startYear: 2009, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '3500': [
      ModelGenerationSpec(startYear: 2009, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'promaster': [
      ModelGenerationSpec(startYear: 2013, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ramtrx': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
  },
  'gmc': {
    'sierra': [
      ModelGenerationSpec(startYear: 1998, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'yukon': [
      ModelGenerationSpec(startYear: 1991, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'acadia': [
      ModelGenerationSpec(startYear: 2006, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'terrain': [
      ModelGenerationSpec(startYear: 2009, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'canyon': [
      ModelGenerationSpec(startYear: 2003, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hummerev': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'cadillac': {
    'escalade': [
      ModelGenerationSpec(startYear: 1998, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'cts': [
      ModelGenerationSpec(startYear: 2002, endYear: 2019, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xt5': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ats': [
      ModelGenerationSpec(startYear: 2012, endYear: 2019, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ct5': [
      ModelGenerationSpec(startYear: 2019, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ct4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ct6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xt4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xt6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lyriq': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'celestiq': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'buick': {
    'enclave': [
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'encore': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lacrosse': [
      ModelGenerationSpec(startYear: 2004, endYear: 2019, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'regal': [
      ModelGenerationSpec(startYear: 1973, endYear: 2020, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'envision': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'envista': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'lincoln': {
    'navigator': [
      ModelGenerationSpec(startYear: 1997, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'continental': [
      ModelGenerationSpec(startYear: 1939, endYear: 2020, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mkz': [
      ModelGenerationSpec(startYear: 2006, endYear: 2020, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'aviator': [
      ModelGenerationSpec(startYear: 2002, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'corsair': [
      ModelGenerationSpec(startYear: 2019, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'nautilus': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'towncar': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'tesla': {
    'models': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'model3': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'modelx': [
      ModelGenerationSpec(startYear: 2015, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'modely': [
      ModelGenerationSpec(startYear: 2020, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cybertruck': [
      ModelGenerationSpec(startYear: 2023, endYear: 2026, engines: ['Dual-Motor AWD', 'Tri-Motor Cyberbeast', 'Single-Motor RWD', 'Electric']),
    ],
    'roadster': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'rivian': {
    'r1t': [
      ModelGenerationSpec(startYear: 2021, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'r1s': [
      ModelGenerationSpec(startYear: 2022, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'edv': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'lucid': {
    'air': [
      ModelGenerationSpec(startYear: 2021, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gravity': [
      ModelGenerationSpec(startYear: 2024, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'pontiac': {
    'firebird': [
      ModelGenerationSpec(startYear: 1967, endYear: 2002, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'grandam': [
      ModelGenerationSpec(startYear: 1973, endYear: 2005, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'g6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2010, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'oldsmobile': {
    'cutlass': [
      ModelGenerationSpec(startYear: 1961, endYear: 1999, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'alero': [
      ModelGenerationSpec(startYear: 1998, endYear: 2004, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'hummer': {
    'h1': [
      ModelGenerationSpec(startYear: 1992, endYear: 2006, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'h2': [
      ModelGenerationSpec(startYear: 2002, endYear: 2009, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'h3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2010, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ev': [
      ModelGenerationSpec(startYear: 2021, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'h2sut': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'plymouth': {
    'voyager': [
      ModelGenerationSpec(startYear: 1974, endYear: 2000, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'barracuda': [
      ModelGenerationSpec(startYear: 1964, endYear: 1974, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'toyota': {
    'corolla': [
      ModelGenerationSpec(startYear: 1966, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'camry': [
      ModelGenerationSpec(startYear: 1982, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rav4': [
      ModelGenerationSpec(startYear: 1994, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'landcruiser': [
      ModelGenerationSpec(startYear: 1951, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'hilux': [
      ModelGenerationSpec(startYear: 1968, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'yaris': [
      ModelGenerationSpec(startYear: 1999, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'prius': [
      ModelGenerationSpec(startYear: 1997, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'highlander': [
      ModelGenerationSpec(startYear: 2000, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fortuner': [
      ModelGenerationSpec(startYear: 2004, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'avalon': [
      ModelGenerationSpec(startYear: 1994, endYear: 2022, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '86': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gr86': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'supra': [
      ModelGenerationSpec(startYear: 1978, endYear: 2002, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
      ModelGenerationSpec(startYear: 2019, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'prado': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tacoma': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tundra': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sienna': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'chr': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'crown': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'corollacross': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'venza': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sequoia': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    '4runner': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'honda': {
    'civic': [
      ModelGenerationSpec(startYear: 1972, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'accord': [
      ModelGenerationSpec(startYear: 1976, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'crv': [
      ModelGenerationSpec(startYear: 1995, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'pilot': [
      ModelGenerationSpec(startYear: 2002, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hrv': [
      ModelGenerationSpec(startYear: 1998, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fit': [
      ModelGenerationSpec(startYear: 2001, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'jazz': [
      ModelGenerationSpec(startYear: 2001, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'odyssey': [
      ModelGenerationSpec(startYear: 1994, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'city': [
      ModelGenerationSpec(startYear: 1981, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'prelude': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    's2000': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'insight': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ridgeline': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'passport': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'brio': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cbr1000rr': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cbr600rr': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cb500f': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'africatwin': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'goldwing': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rebel500': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'grom': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'supercub': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'shadow': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'nc750x': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'nissan': {
    'altima': [
      ModelGenerationSpec(startYear: 1992, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sentra': [
      ModelGenerationSpec(startYear: 1982, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rogue': [
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'patrol': [
      ModelGenerationSpec(startYear: 1951, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'navara': [
      ModelGenerationSpec(startYear: 1985, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'frontier': [
      ModelGenerationSpec(startYear: 1985, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'qashqai': [
      ModelGenerationSpec(startYear: 2006, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'micra': [
      ModelGenerationSpec(startYear: 1982, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gtr': [
      ModelGenerationSpec(startYear: 1969, endYear: 2002, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'maxima': [
      ModelGenerationSpec(startYear: 1981, endYear: 2023, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sunny': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xtrail': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'pathfinder': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'murano': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '370z': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'kicks': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'juke': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'patrolsafari': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'z': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ariya': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'terra': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'mazda': {
    'mazda2': [
      ModelGenerationSpec(startYear: 1996, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mazda3': [
      ModelGenerationSpec(startYear: 2003, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mazda6': [
      ModelGenerationSpec(startYear: 2002, endYear: 2021, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cx5': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cx9': [
      ModelGenerationSpec(startYear: 2006, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mx5miata': [
      ModelGenerationSpec(startYear: 1989, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cx30': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rx7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rx8': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cx90': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cx3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'bt50': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cx50': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cx60': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cx80': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'subaru': {
    'impreza': [
      ModelGenerationSpec(startYear: 1992, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'outback': [
      ModelGenerationSpec(startYear: 1994, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'forester': [
      ModelGenerationSpec(startYear: 1997, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'legacy': [
      ModelGenerationSpec(startYear: 1989, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xv': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'crosstrek': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'wrx': [
      ModelGenerationSpec(startYear: 1992, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'brz': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ascent': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'solterra': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'mitsubishi': {
    'lancer': [
      ModelGenerationSpec(startYear: 1973, endYear: 2017, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'outlander': [
      ModelGenerationSpec(startYear: 2001, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'pajero': [
      ModelGenerationSpec(startYear: 1982, endYear: 2021, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'asx': [
      ModelGenerationSpec(startYear: 2010, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'triton': [
      ModelGenerationSpec(startYear: 1978, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'l200': [
      ModelGenerationSpec(startYear: 1978, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'eclipsecross': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mirage': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'montero': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'monterosport': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'attrage': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xpander': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'suzuki': {
    'swift': [
      ModelGenerationSpec(startYear: 1983, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'vitara': [
      ModelGenerationSpec(startYear: 1988, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'jimny': [
      ModelGenerationSpec(startYear: 1970, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'alto': [
      ModelGenerationSpec(startYear: 1979, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'baleno': [
      ModelGenerationSpec(startYear: 1995, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'celerio': [
      ModelGenerationSpec(startYear: 2009, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ertiga': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'dzire': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ciaz': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'scross': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'grandvitara': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ignis': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hayabusa': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gsxr1000': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gsxr750': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gsxs750': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sv650': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'vstrom650': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'boulevard': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'drz400': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'lexus': {
    'rx': [
      ModelGenerationSpec(startYear: 1998, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'es': [
      ModelGenerationSpec(startYear: 1989, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'is': [
      ModelGenerationSpec(startYear: 1998, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lx': [
      ModelGenerationSpec(startYear: 1996, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'nx': [
      ModelGenerationSpec(startYear: 2014, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gx': [
      ModelGenerationSpec(startYear: 2002, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ls': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gs': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ux': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lc': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rc': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tx': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rz': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lm': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'infiniti': {
    'q50': [
      ModelGenerationSpec(startYear: 2013, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'qx60': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'qx80': [
      ModelGenerationSpec(startYear: 2010, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'g37': [
      ModelGenerationSpec(startYear: 2007, endYear: 2013, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'q60': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'qx50': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'qx55': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'g35': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'qx70': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fx35': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'acura': {
    'tlx': [
      ModelGenerationSpec(startYear: 2014, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mdx': [
      ModelGenerationSpec(startYear: 2000, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rdx': [
      ModelGenerationSpec(startYear: 2006, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ilx': [
      ModelGenerationSpec(startYear: 2012, endYear: 2022, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'integra': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'nsx': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tsx': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'zdx': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'daihatsu': {
    'terios': [
      ModelGenerationSpec(startYear: 1997, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sirion': [
      ModelGenerationSpec(startYear: 1998, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xenia': [
      ModelGenerationSpec(startYear: 2004, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'charade': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mira': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'copen': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rocky': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tanto': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'isuzu': {
    'dmax': [
      ModelGenerationSpec(startYear: 2002, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'mux': [
      ModelGenerationSpec(startYear: 2013, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'trooper': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rodeo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'nseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'eseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'giga': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'forward': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'elf': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'datsun': {
    'go': [
      ModelGenerationSpec(startYear: 2013, endYear: 2022, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'redigo': [
      ModelGenerationSpec(startYear: 2016, endYear: 2022, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'volkswagen': {
    'golf': [
      ModelGenerationSpec(startYear: 1974, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'passat': [
      ModelGenerationSpec(startYear: 1973, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'polo': [
      ModelGenerationSpec(startYear: 1975, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tiguan': [
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'jetta': [
      ModelGenerationSpec(startYear: 1979, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'touareg': [
      ModelGenerationSpec(startYear: 2002, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'beetle': [
      ModelGenerationSpec(startYear: 1938, endYear: 2019, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'atlas': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'id4': [
      ModelGenerationSpec(startYear: 2020, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'arteon': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'id3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'id5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'idbuzz': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'transporter': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'amarok': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'scirocco': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'troc': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tcross': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'taigo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'teramont': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'caddy': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'bmw': {
    '3series': [
      ModelGenerationSpec(startYear: 1975, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '5series': [
      ModelGenerationSpec(startYear: 1972, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'x5': [
      ModelGenerationSpec(startYear: 1999, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'x3': [
      ModelGenerationSpec(startYear: 2003, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '7series': [
      ModelGenerationSpec(startYear: 1977, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '1series': [
      ModelGenerationSpec(startYear: 2004, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'x1': [
      ModelGenerationSpec(startYear: 2009, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'm3': [
      ModelGenerationSpec(startYear: 1986, endYear: 1991, engines: ['2.3L I4', '2.5L I4']),
      ModelGenerationSpec(startYear: 1992, endYear: 1999, engines: ['3.0L I6', '3.2L I6']),
      ModelGenerationSpec(startYear: 2000, endYear: 2006, engines: ['3.2L I6']),
      ModelGenerationSpec(startYear: 2007, endYear: 2013, engines: ['4.0L V8']),
      ModelGenerationSpec(startYear: 2014, endYear: 2018, engines: ['3.0L Twin-Turbo I6']),
      ModelGenerationSpec(startYear: 2020, endYear: 2026, engines: ['3.0L Twin-Turbo I6']),
    ],
    'i4': [
      ModelGenerationSpec(startYear: 2021, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'x6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'm5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'x7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ix': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '2series': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '4series': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '8series': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'z4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'x4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xm': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'i7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'mercedesbenz': {
    'cclass': [
      ModelGenerationSpec(startYear: 1993, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'eclass': [
      ModelGenerationSpec(startYear: 1953, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sclass': [
      ModelGenerationSpec(startYear: 1972, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'glc': [
      ModelGenerationSpec(startYear: 2015, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gle': [
      ModelGenerationSpec(startYear: 1997, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'aclass': [
      ModelGenerationSpec(startYear: 1997, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cla': [
      ModelGenerationSpec(startYear: 2013, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gclass': [
      ModelGenerationSpec(startYear: 1979, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'eqa': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'eqs': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'gla': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'vito': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'actros': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'bclass': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cls': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'glb': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gls': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sl': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'eqe': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'eqv': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'sprinter': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'audi': {
    'a3': [
      ModelGenerationSpec(startYear: 1996, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'a4': [
      ModelGenerationSpec(startYear: 1994, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'a6': [
      ModelGenerationSpec(startYear: 1994, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'q5': [
      ModelGenerationSpec(startYear: 2008, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'q7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2015, engines: ['3.0L TDI', '3.6L FSI V6', '4.2L FSI V8', '6.0L V12 TDI']),
      ModelGenerationSpec(startYear: 2015, endYear: 2026, engines: ['2.0L TFSI', '3.0L TFSI V6', '3.0L TDI V6', '4.0L TFSI V8 (SQ7)']),
    ],
    'a8': [
      ModelGenerationSpec(startYear: 1994, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'q3': [
      ModelGenerationSpec(startYear: 2011, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'q8': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tt': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'r8': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'etron': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'a5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'a7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'q2': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'etrongt': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'rs6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'rs3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'rs7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
  },
  'porsche': {
    '911': [
      ModelGenerationSpec(startYear: 1963, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cayenne': [
      ModelGenerationSpec(startYear: 2002, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'macan': [
      ModelGenerationSpec(startYear: 2014, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'panamera': [
      ModelGenerationSpec(startYear: 2009, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'taycan': [
      ModelGenerationSpec(startYear: 2019, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    '718boxster': [
      ModelGenerationSpec(startYear: 1996, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cayman': [
      ModelGenerationSpec(startYear: 1996, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'boxster': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '718cayman': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'carreragt': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '918spyder': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'opel': {
    'astra': [
      ModelGenerationSpec(startYear: 1991, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'corsa': [
      ModelGenerationSpec(startYear: 1982, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'insignia': [
      ModelGenerationSpec(startYear: 2008, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mokka': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'grandland': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'crossland': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'karl': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'adam': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'zafira': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'combo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'vivaro': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'smart': {
    'fortwo': [
      ModelGenerationSpec(startYear: 1998, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'forfour': [
      ModelGenerationSpec(startYear: 2004, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '1': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'renault': {
    'clio': [
      ModelGenerationSpec(startYear: 1990, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'megane': [
      ModelGenerationSpec(startYear: 1995, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'captur': [
      ModelGenerationSpec(startYear: 2013, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'duster': [
      ModelGenerationSpec(startYear: 2010, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'kadjar': [
      ModelGenerationSpec(startYear: 2015, endYear: 2023, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'talisman': [
      ModelGenerationSpec(startYear: 2015, endYear: 2022, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'twingo': [
      ModelGenerationSpec(startYear: 1992, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'symbol': [
      ModelGenerationSpec(startYear: 1999, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'logan': [
      ModelGenerationSpec(startYear: 1999, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'kwid': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'fluence': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'koleos': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'austral': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'arkana': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'zoe': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'scenic': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'trafic': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'master': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'peugeot': {
    '208': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '308': [
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '3008': [
      ModelGenerationSpec(startYear: 2009, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '508': [
      ModelGenerationSpec(startYear: 2010, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '2008': [
      ModelGenerationSpec(startYear: 2013, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '5008': [
      ModelGenerationSpec(startYear: 2009, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '206207': [
      ModelGenerationSpec(startYear: 1998, endYear: 2014, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '206': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '207': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '307': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '108': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '301': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '408': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rifter': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'partner': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'boxer': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'citroen': {
    'c3': [
      ModelGenerationSpec(startYear: 2002, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'c4': [
      ModelGenerationSpec(startYear: 2004, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'c5': [
      ModelGenerationSpec(startYear: 2000, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'berlingo': [
      ModelGenerationSpec(startYear: 1996, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'celysee': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'jumper': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'c3aircross': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'c4cactus': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'c5aircross': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'jumpy': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'dsautomobiles': {
    'ds3': [
      ModelGenerationSpec(startYear: 2010, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ds4': [
      ModelGenerationSpec(startYear: 2011, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ds7': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'bugatti': {
    'veyron': [
      ModelGenerationSpec(startYear: 2005, endYear: 2015, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'chiron': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'divo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'centodieci': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mistral': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'bolide': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'alpine': {
    'a110': [
      ModelGenerationSpec(startYear: 1961, endYear: 1977, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'a290': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'a310': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'a610': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'hyundai': {
    'elantra': [
      ModelGenerationSpec(startYear: 1990, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sonata': [
      ModelGenerationSpec(startYear: 1985, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tucson': [
      ModelGenerationSpec(startYear: 2004, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'santafe': [
      ModelGenerationSpec(startYear: 2000, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'accent': [
      ModelGenerationSpec(startYear: 1994, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'i10': [
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'i20': [
      ModelGenerationSpec(startYear: 2008, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'creta': [
      ModelGenerationSpec(startYear: 2014, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'palisade': [
      ModelGenerationSpec(startYear: 2018, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'kona': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'i30': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'veloster': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'azera': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ioniq5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ioniq6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'staria': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tuscani': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'genesiscoupe': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'kia': {
    'sportage': [
      ModelGenerationSpec(startYear: 1993, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sorento': [
      ModelGenerationSpec(startYear: 2002, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cerato': [
      ModelGenerationSpec(startYear: 1996, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'forte': [
      ModelGenerationSpec(startYear: 1996, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rio': [
      ModelGenerationSpec(startYear: 2000, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'optima': [
      ModelGenerationSpec(startYear: 2000, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'k5': [
      ModelGenerationSpec(startYear: 2000, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'picanto': [
      ModelGenerationSpec(startYear: 2004, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'seltos': [
      ModelGenerationSpec(startYear: 2019, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'soul': [
      ModelGenerationSpec(startYear: 2008, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'carnival': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'stinger': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'pegas': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'telluride': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'sonet': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'ev6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'ev9': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'k3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'k8': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'k900': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cadenza': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'genesis': {
    'g70': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'g80': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'g90': [
      ModelGenerationSpec(startYear: 2008, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gv70': [
      ModelGenerationSpec(startYear: 2020, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gv80': [
      ModelGenerationSpec(startYear: 2020, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gv60': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gv70electrified': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'ssangyong': {
    'rexton': [
      ModelGenerationSpec(startYear: 2001, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'korando': [
      ModelGenerationSpec(startYear: 1983, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tivoli': [
      ModelGenerationSpec(startYear: 2015, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'actyon': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'musso': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'torres': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'kyron': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'chairman': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'daewoo': {
    'lanos': [
      ModelGenerationSpec(startYear: 1997, endYear: 2002, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'nubira': [
      ModelGenerationSpec(startYear: 1997, endYear: 2003, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'matiz': [
      ModelGenerationSpec(startYear: 1998, endYear: 2015, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lacetti': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'leganza': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tosca': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cielo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'espero': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'fiat': {
    '500': [
      ModelGenerationSpec(startYear: 1957, endYear: 1975, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'panda': [
      ModelGenerationSpec(startYear: 1980, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tipo': [
      ModelGenerationSpec(startYear: 1988, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'punto': [
      ModelGenerationSpec(startYear: 1993, endYear: 2018, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'doblo': [
      ModelGenerationSpec(startYear: 2000, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ducato': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '500x': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '500l': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'argo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cronos': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'pulse': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fastback': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'alfaromeo': {
    'giulia': [
      ModelGenerationSpec(startYear: 1962, endYear: 1978, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
      ModelGenerationSpec(startYear: 2015, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'stelvio': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'giulietta': [
      ModelGenerationSpec(startYear: 2010, endYear: 2020, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'mito': [
      ModelGenerationSpec(startYear: 2008, endYear: 2018, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tonale': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '4c': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '8cspider': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'brera': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '159': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'lancia': {
    'ypsilon': [
      ModelGenerationSpec(startYear: 1995, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'delta': [
      ModelGenerationSpec(startYear: 1979, endYear: 2014, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'thema': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'stratos': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'flavia': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'ferrari': {
    '488': [
      ModelGenerationSpec(startYear: 2015, endYear: 2019, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'f8tributo': [
      ModelGenerationSpec(startYear: 2019, endYear: 2022, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'roma': [
      ModelGenerationSpec(startYear: 2020, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sf90': [
      ModelGenerationSpec(startYear: 2019, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '812superfast': [
      ModelGenerationSpec(startYear: 2017, endYear: 2022, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'portofino': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'laferrari': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'purosangue': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '296gtb': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'enzo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '458italia': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'california': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'lamborghini': {
    'huracan': [
      ModelGenerationSpec(startYear: 2014, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'aventador': [
      ModelGenerationSpec(startYear: 2011, endYear: 2022, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'urus': [
      ModelGenerationSpec(startYear: 2018, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gallardo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'murcielago': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'diablo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'countach': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'revuelto': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'maserati': {
    'ghibli': [
      ModelGenerationSpec(startYear: 2013, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'levante': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'quattroporte': [
      ModelGenerationSpec(startYear: 1963, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'granturismo': [
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mc20': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'grecale': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'grancabrio': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'abarth': {
    '595': [
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '500': [
      ModelGenerationSpec(startYear: 2008, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '695': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '124spider': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'pulseabarth': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fastbackabarth': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'landrover': {
    'rangerover': [
      ModelGenerationSpec(startYear: 1970, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'discovery': [
      ModelGenerationSpec(startYear: 1989, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'defender': [
      ModelGenerationSpec(startYear: 1983, endYear: 2016, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
      ModelGenerationSpec(startYear: 2020, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'evoque': [
      ModelGenerationSpec(startYear: 2011, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'freelander': [
      ModelGenerationSpec(startYear: 1997, endYear: 2014, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rangeroversport': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'rangeroverevoque': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'rangerovervelar': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'discoverysport': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'jaguar': {
    'xe': [
      ModelGenerationSpec(startYear: 2015, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xf': [
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fpace': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ftype': [
      ModelGenerationSpec(startYear: 2013, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'epace': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xj': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ipace': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'stype': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xtype': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'mini': {
    'cooper': [
      ModelGenerationSpec(startYear: 2001, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'countryman': [
      ModelGenerationSpec(startYear: 2010, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'clubman': [
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'paceman': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'coopers': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'one': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'johncooperworks': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'astonmartin': {
    'db11': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'vantage': [
      ModelGenerationSpec(startYear: 1972, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'dbx': [
      ModelGenerationSpec(startYear: 2020, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'dbs': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'vanquish': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'db12': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'valhalla': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'valkyrie': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rapide': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'bentley': {
    'continentalgt': [
      ModelGenerationSpec(startYear: 2003, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'bentayga': [
      ModelGenerationSpec(startYear: 2015, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'flyingspur': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mulsanne': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'azure': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'brooklands': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'rollsroyce': {
    'phantom': [
      ModelGenerationSpec(startYear: 1925, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ghost': [
      ModelGenerationSpec(startYear: 2009, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cullinan': [
      ModelGenerationSpec(startYear: 2018, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'wraith': [
      ModelGenerationSpec(startYear: 2013, endYear: 2023, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'dawn': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'spectre': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'vauxhall': {
    'corsa': [
      ModelGenerationSpec(startYear: 1982, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'astra': [
      ModelGenerationSpec(startYear: 1991, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'insignia': [
      ModelGenerationSpec(startYear: 2008, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mokka': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'grandland': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'crossland': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'combo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'zafira': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'mg': {
    'mg3': [
      ModelGenerationSpec(startYear: 2011, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mg5': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'zs': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hs': [
      ModelGenerationSpec(startYear: 2018, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mgzs': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mg6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mghs': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mgrx5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mgrx8': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mggt': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mgone': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mg4ev': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'mgcyberster': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
  },
  'lotus': {
    'elise': [
      ModelGenerationSpec(startYear: 1996, endYear: 2021, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'evora': [
      ModelGenerationSpec(startYear: 2009, endYear: 2021, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'emira': [
      ModelGenerationSpec(startYear: 2021, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'exige': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'eletre': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'evija': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'mclaren': {
    '570s': [
      ModelGenerationSpec(startYear: 2015, endYear: 2021, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '720s': [
      ModelGenerationSpec(startYear: 2017, endYear: 2022, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gt': [
      ModelGenerationSpec(startYear: 2019, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'artura': [
      ModelGenerationSpec(startYear: 2021, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'p1': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'senna': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '750s': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '650s': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '600lt': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'speedtail': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'volvo': {
    'xc90': [
      ModelGenerationSpec(startYear: 2002, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xc60': [
      ModelGenerationSpec(startYear: 2008, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    's60': [
      ModelGenerationSpec(startYear: 2000, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'v60': [
      ModelGenerationSpec(startYear: 2010, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xc40': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'saab': {
    '93': [
      ModelGenerationSpec(startYear: 1998, endYear: 2012, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '95': [
      ModelGenerationSpec(startYear: 1997, endYear: 2012, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'seat': {
    'ibiza': [
      ModelGenerationSpec(startYear: 1984, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'leon': [
      ModelGenerationSpec(startYear: 1999, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ateca': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'arona': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'skoda': {
    'octavia': [
      ModelGenerationSpec(startYear: 1996, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fabia': [
      ModelGenerationSpec(startYear: 1999, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'superb': [
      ModelGenerationSpec(startYear: 2001, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'kodiaq': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'karoq': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'dacia': {
    'duster': [
      ModelGenerationSpec(startYear: 2010, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sandero': [
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'logan': [
      ModelGenerationSpec(startYear: 2004, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'spring': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'jogger': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lodgy': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'dokker': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'proton': {
    'saga': [
      ModelGenerationSpec(startYear: 1985, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'x70': [
      ModelGenerationSpec(startYear: 2018, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'persona': [
      ModelGenerationSpec(startYear: 2007, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
  },
  'perodua': {
    'myvi': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'axia': [
      ModelGenerationSpec(startYear: 2014, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'bezza': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'tata': {
    'nexon': [
      ModelGenerationSpec(startYear: 2017, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'harrier': [
      ModelGenerationSpec(startYear: 2019, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tiago': [
      ModelGenerationSpec(startYear: 2016, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'safari': [
      ModelGenerationSpec(startYear: 1998, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'mahindra': {
    'scorpio': [
      ModelGenerationSpec(startYear: 2002, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xuv700': [
      ModelGenerationSpec(startYear: 2021, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'thar': [
      ModelGenerationSpec(startYear: 2010, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'bolero': [
      ModelGenerationSpec(startYear: 2000, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'geely': {
    'coolray': [
      ModelGenerationSpec(startYear: 2018, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'emgrand': [
      ModelGenerationSpec(startYear: 2009, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'azkarra': [
      ModelGenerationSpec(startYear: 2019, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tugella': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'monjaro': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'okavango': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'geometryc': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'binray': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'preface': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'byd': {
    'atto3': [
      ModelGenerationSpec(startYear: 2022, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'han': [
      ModelGenerationSpec(startYear: 2020, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'song': [
      ModelGenerationSpec(startYear: 2018, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'dolphin': [
      ModelGenerationSpec(startYear: 2021, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'f3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'qin': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tang': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'seagull': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'seal': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'chazor': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'songplus': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'yuanplus': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'greatwall': {
    'havalh6': [
      ModelGenerationSpec(startYear: 2011, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'poer': [
      ModelGenerationSpec(startYear: 2020, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'chery': {
    'tiggo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'arrizo': [
      ModelGenerationSpec(startYear: 2013, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tiggo7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tiggo8': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'arrizo6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'qq': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tiggo2': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tiggo4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tiggo7pro': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tiggo8pro': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'omoda5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'changan': {
    'cs35': [
      ModelGenerationSpec(startYear: 2012, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cs75': [
      ModelGenerationSpec(startYear: 2014, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'alsvin': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'unik': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'unit': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'univ': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'eado': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cs85': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cs95': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hunter': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'maybach': {
    '57': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '62': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sclassmaybach': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'glsmaybach': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'alpina': {
    'b3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'b4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'b5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'b7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'b8': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xb7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'd3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'd4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'd5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'brabus': {
    'rocket': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'gclassbrabus': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '800': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '900': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'shadow': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'kgmobility': {
    'torres': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rexton': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tivoli': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'korando': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'musso': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'pagani': {
    'zonda': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'huayra': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'utopia': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'ds': {
    'ds3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ds4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ds7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ds9': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ds3crossback': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ds7crossback': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'haval': {
    'h6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'jolion': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'dargo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'h9': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'f7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'h2': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'nio': {
    'es6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'es8': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'et5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'et7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'ec6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ec7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ep9': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'el6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'el7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'xpeng': {
    'g3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'p7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'p5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'g9': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'g6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'x9': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'liauto': {
    'l7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'l8': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'l9': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'one': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mega': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'zeekr': {
    '001': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '009': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'x': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '007': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'lynkco': {
    '01': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '02': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '03': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '05': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '06': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '08': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '09': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'hongqi': {
    'h5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'h9': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hs5': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ehs9': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hs3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hs7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hq9': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'yamaha': {
    'yzfr1': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'yzfr6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mt07': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mt09': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mt10': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tnr700': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'bolt': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xsr900': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'yz450f': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'vstar': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'kawasaki': {
    'ninjah2': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ninjazx10r': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ninjazx6r': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ninja400': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'z900': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'z650': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'versys650': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'vulcans': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'klx300': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'bmwmotorrad': {
    'r1250gs': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    's1000rr': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'f850gs': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'g310r': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rninet': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'k1600': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    's1000xr': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'harleydavidson': {
    'sportsters': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'iron883': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'streetglide': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'roadglide': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'fatboy': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'panamerica1250': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lowriders': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'heritageclassic': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'indian': {
    'scout': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'chief': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'chieftain': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'roadmaster': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ftr1200': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'challenger': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'ducati': {
    'panigalev4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'monster': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'multistradav4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'diavel': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'scrambler': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'streetfighterv4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'hypermotard': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'aprilia': {
    'rsv4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'tuonov4': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rs660': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'tuareg660': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'srgt': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'vespa': {
    'primavera': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sprint': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gtssuper': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'seigiorni': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'elettrica': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'triumph': {
    'bonnevillet120': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'streettriple': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'speedtriple': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tiger900': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tiger1200': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rocket3': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'scrambler1200': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
  },
  'cfmoto': {
    '450sr': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '650nk': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '800mt': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '700clx': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '300nk': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'papio': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'royalenfield': {
    'classic350': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'meteor350': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
    'himalayan': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'interceptor650': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'continentalgt650': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'bullet350': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'ktm': {
    '390duke': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '890duke': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '1290superduker': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '390adventure': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '890adventure': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '1290superadventure': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rc390': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'mercedesbenztrucks': {
    'actros': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'arocs': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'atego': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'unimog': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'econic': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'zetros': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['Electric Motor', 'Battery EV', 'Dual-Motor AWD']),
    ],
  },
  'man': {
    'tgx': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tgs': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tgm': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tgl': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tge': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'volvotrucks': {
    'fh16': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fh': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fm': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fmx': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fe': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fl': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'vnl': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'vnr': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'scania': {
    'rseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['3.0L Twin-Turbo', '4.0L V8', '3.8L Twin-Turbo V6', '5.2L V10', '4.4L Twin-Turbo V8']),
    ],
    'sseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'gseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'pseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xtrange': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'daf': {
    'xg': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xf': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xd': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xb': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cf': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lf': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'hino': {
    '300series': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '500series': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '700series': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'dutro': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ranger': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['2.8L Turbo Diesel', '3.5L Twin-Turbo V6', '5.3L V8', '6.2L V8', '6.7L Turbo Diesel', '4.0L V6']),
    ],
    'profia': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'mitsubishifuso': {
    'canter': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'fighter': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'supergreat': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ecanter': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'kenworth': {
    't680': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    't880': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'w990': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    't380': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'c500': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'k270': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'peterbilt': {
    'model579': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'model389': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'model567': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'model520': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'model536': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'model220': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'freightliner': {
    'cascadia': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'm2106': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'm2112': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '108sd': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    '114sd': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'ecascadia': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'mack': {
    'anthem': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'pinnacle': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'granite': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'terrapro': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lr': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mdseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'international': {
    'ltseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'rhseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hvseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hxseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mvseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'cvseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'lonestar': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'iveco': {
    'sway': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tway': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'xway': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'eurocargo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'daily': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'stralis': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'trakker': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'renaulttrucks': {
    'trange': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'crange': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'krange': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'drange': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'master': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'thigh': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'dongfengtrucks': {
    'tianlong': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'chenglong': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tianjin': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'duolika': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'fawjiefang': {
    'j7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'j6p': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'jh6': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'j6m': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'tigerv': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'sinotruk': {
    'howo': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'sitrax': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'howo7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'a7': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
  'hyundaitrucks': {
    'xcient': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'mighty': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'pavise': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
    'hdseries': [
      ModelGenerationSpec(startYear: 2005, endYear: 2026, engines: ['1.4L', '1.6L', '2.0L', '2.5L', '3.0L V6', '1.5L Turbo', '2.0L Turbo', '2.0L Hybrid']),
    ],
  },
};

List<ModelGenerationSpec>? _findSpecsForModel(String brand, String model) {
  final cleanBrand = _cleanKey(brand);
  final cleanModel = _cleanKey(model);
  if (cleanBrand.isEmpty) return null;

  Map<String, List<ModelGenerationSpec>>? brandMap;
  for (final bEntry in vehicleSpecsDatabase.entries) {
    final dbBrandKey = _cleanKey(bEntry.key);
    if (cleanBrand == dbBrandKey || 
        (dbBrandKey.length >= 3 && cleanBrand.length >= 3 && (cleanBrand.contains(dbBrandKey) || dbBrandKey.contains(cleanBrand)))) {
      brandMap = bEntry.value;
      break;
    }
  }

  if (brandMap == null) return null;

  if (cleanModel.isEmpty) {
    final List<ModelGenerationSpec> allBrandSpecs = [];
    for (final specs in brandMap.values) {
      allBrandSpecs.addAll(specs);
    }
    return allBrandSpecs;
  }

  // 1. Exact model match
  for (final mEntry in brandMap.entries) {
    final dbModelKey = _cleanKey(mEntry.key);
    if (cleanModel == dbModelKey) {
      return mEntry.value;
    }
  }

  // 2. Strong prefix/contains match for model keys >= 3 chars
  for (final mEntry in brandMap.entries) {
    final dbModelKey = _cleanKey(mEntry.key);
    if (dbModelKey.length >= 3 && cleanModel.length >= 3) {
      if (cleanModel.startsWith(dbModelKey) || dbModelKey.startsWith(cleanModel)) {
        return mEntry.value;
      }
    }
  }

  return null;
}

List<String> getYearsForModel(String brand, String model) {
  final specs = _findSpecsForModel(brand, model);
  final Set<int> yearSet = {};

  if (specs != null && specs.isNotEmpty) {
    for (final spec in specs) {
      for (int y = spec.startYear; y <= spec.endYear; y++) {
        yearSet.add(y);
      }
    }
  }

  if (yearSet.isEmpty) {
    final currentYear = DateTime.now().year;
    return List<String>.generate(currentYear - 2005 + 1, (i) => (currentYear - i).toString());
  }

  final sortedYears = yearSet.toList()..sort((a, b) => b.compareTo(a));
  return sortedYears.map((y) => y.toString()).toList();
}

List<String> getEnginesForModelAndYear(String brand, String model, [String? yearStr]) {
  final specs = _findSpecsForModel(brand, model);
  final Set<String> engineSet = {};

  final targetYear = yearStr != null ? int.tryParse(yearStr.trim()) : null;

  if (specs != null && specs.isNotEmpty) {
    for (final spec in specs) {
      if (targetYear != null) {
        if (targetYear >= spec.startYear && targetYear <= spec.endYear) {
          engineSet.addAll(spec.engines);
        }
      } else {
        engineSet.addAll(spec.engines);
      }
    }
  }

  if (engineSet.isEmpty) {
    return [
      '1.0L', '1.2L', '1.4L', '1.5L', '1.6L', '1.8L', '2.0L',
      '2.4L', '2.5L', '3.0L', '3.5L', '4.0L', '5.0L',
      '1.5L Turbo', '2.0L Turbo', '3.0L Turbo', '2.0L Hybrid', '2.5L Hybrid',
    ];
  }

  return engineSet.toList();
}
