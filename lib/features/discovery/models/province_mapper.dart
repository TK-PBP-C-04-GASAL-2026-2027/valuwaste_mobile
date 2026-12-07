const Map<String, List<String>> provinceToCities = {
  'Aceh': ['banda aceh', 'lhokseumawe', 'langsa', 'sabang', 'subulussalam', 'aceh'],
  'Sumatera Utara': ['medan', 'binjai', 'tebing tinggi', 'pematangsiantar', 'tanjungbalai', 'sibolga', 'padangsidimpuan', 'deli serdang'],
  'Sumatera Barat': ['padang', 'bukittinggi', 'payakumbuh', 'solok', 'sawahlunto', 'pariaman'],
  'Riau': ['pekanbaru', 'dumai', 'siak', 'kampar', 'bengkalis'],
  'Kepulauan Riau': ['batam', 'tanjungpinang', 'bintan', 'karimun'],
  'Jambi': ['jambi', 'sungai penuh', 'muaro jambi', 'bungo'],
  'Sumatera Selatan': ['palembang', 'lubuklinggau', 'prabumulih', 'pagar alam', 'banyuasin'],
  'Kepulauan Bangka Belitung': ['pangkalpinang', 'bangka', 'belitung'],
  'Bengkulu': ['bengkulu', 'rejang lebong'],
  'Lampung': ['bandar lampung', 'metro', 'lampung'],
  'DKI Jakarta': [
    'jakarta',
    'jakarta pusat',
    'jakarta utara',
    'jakarta barat',
    'jakarta selatan',
    'jakarta timur',
    'kepulauan seribu',
  ],
  'Jawa Barat': [
    'bandung',
    'bekasi',
    'bogor',
    'depok',
    'cimahi',
    'cirebon',
    'sukabumi',
    'tasikmalaya',
    'banjar',
    'karawang',
    'purwakarta',
    'subang',
    'garut',
    'sumedang',
    'indramayu',
    'majalengka',
    'kuningan',
    'ciamis',
    'cianjur',
    'pangandaran',
  ],
  'Banten': [
    'tangerang',
    'tangerang selatan',
    'serang',
    'cilegon',
    'lebak',
    'pandeglang',
  ],
  'Jawa Tengah': [
    'semarang',
    'surakarta',
    'solo',
    'magelang',
    'salatiga',
    'pekalongan',
    'tegal',
    'banyumas',
    'purwokerto',
    'cilacap',
    'klaten',
    'kudus',
    'jepara',
    'kendal',
    'demak',
    'boyolali',
    'sukoharjo',
    'karanganyar',
  ],
  'DI Yogyakarta': [
    'yogyakarta',
    'jogja',
    'sleman',
    'bantul',
    'kulon progo',
    'gunungkidul',
  ],
  'Jawa Timur': [
    'surabaya',
    'malang',
    'batu',
    'sidoarjo',
    'gresik',
    'kediri',
    'blitar',
    'madiun',
    'mojokerto',
    'pasuruan',
    'probolinggo',
    'jember',
    'banyuwangi',
    'lamongan',
    'tuban',
    'bojonegoro',
    'jombang',
    'tulungagung',
  ],
  'Bali': ['denpasar', 'badung', 'gianyar', 'tabanan', 'buleleng', 'klungkung', 'bangli', 'karangasem', 'jembrana'],
  'Nusa Tenggara Barat': ['mataram', 'bima', 'lombok', 'sumbawa'],
  'Nusa Tenggara Timur': ['kupang', 'ende', 'maumere', 'labuan bajo', 'flores', 'sumba'],
  'Kalimantan Barat': ['pontianak', 'singkawang', 'kubu raya', 'ketapang', 'sintang'],
  'Kalimantan Tengah': ['palangka raya', 'sampit', 'pangkalan bun', 'kapuas'],
  'Kalimantan Selatan': ['banjarmasin', 'banjarbaru', 'martapura', 'tabalong'],
  'Kalimantan Timur': ['samarinda', 'balikpapan', 'bontang', 'kutai', 'berau'],
  'Kalimantan Utara': ['tarakan', 'tanjung selor', 'nunukan', 'malinau'],
  'Sulawesi Utara': ['manado', 'bitung', 'tomohon', 'kotamobagu', 'minahasa'],
  'Gorontalo': ['gorontalo', 'limboto'],
  'Sulawesi Tengah': ['palu', 'luwuk', 'poso', 'donggala'],
  'Sulawesi Barat': ['mamuju', 'majene', 'polewali mandar'],
  'Sulawesi Selatan': ['makassar', 'parepare', 'palopo', 'gowa', 'maros', 'bone'],
  'Sulawesi Tenggara': ['kendari', 'baubau', 'konawe', 'kolaka'],
  'Maluku': ['ambon', 'tual', 'maluku'],
  'Maluku Utara': ['ternate', 'tidore', 'sofifi', 'halmahera'],
  'Papua': ['jayapura', 'biak', 'sentani'],
  'Papua Barat': ['manokwari', 'fakfak', 'kaimana'],
  'Papua Selatan': ['merauke', 'asmat', 'mappi'],
  'Papua Tengah': ['nabire', 'timika', 'mimika'],
  'Papua Pegunungan': ['wamena', 'jayawijaya'],
  'Papua Barat Daya': ['sorong', 'raja ampat'],
};

List<String> get allProvinceOptions => [
      'All Provinces',
      ...provinceToCities.keys,
    ];

/// Mengembalikan true jika string lokasi/kota cocok dengan provinsi terpilih.
bool locationMatchesProvince(String location, String selectedProvince) {
  if (selectedProvince == 'All Provinces') return true;

  final normalizedLoc = location.toLowerCase();
  if (normalizedLoc.contains(selectedProvince.toLowerCase())) {
    return true;
  }

  final cities = provinceToCities[selectedProvince] ?? const [];
  for (final city in cities) {
    if (normalizedLoc.contains(city)) {
      return true;
    }
  }
  return false;
}