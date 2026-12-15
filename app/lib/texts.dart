import 'more_texts.dart';

class Question {
  const Question(this.prompt, this.options, this.answer);
  final String prompt;
  final List<String> options;
  final int answer;
}

/// Yayınlanan metin değiştirilmez; düzeltme yeni bir id ile eklenir (ör. "orman-v2").
class ReadingText {
  const ReadingText(
    this.id,
    this.level,
    this.title,
    this.body,
    this.questions, {
    this.words = const {},
    this.order = const [],
  });
  final String id;
  final int level;
  final String title;
  final String body;
  final List<Question> questions;

  /// Harita oyunları için: metinde geçen kelime → anlamı.
  final Map<String, String> words;

  /// Metindeki sırasıyla dört olay ya da bilgi.
  final List<String> order;

  int get wordCount => countWords(body);
}

final _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);

int countWords(String s) => s.split(RegExp(r'\s+')).where((w) => w.contains(_letterOrDigit)).length;

// Her seviyenin ilk altı metni, sırasıyla dünya bölgelerinindir.
// Taslak içerik: yayından önce eğitim uzmanı incelemesi gerekir.
const texts = [
  ReadingText(
    'tohum-v1',
    1,
    'Küçük Tohum',
    'Can bir saksıya toprak koydu. Toprağın içine bir fasulye tohumu bıraktı. Sonra tohumu biraz suladı.\n\n'
        'Ertesi gün saksıya baktı. Hiçbir şey görmedi. Can üzüldü. Dedesi, "Tohumun zamana ihtiyacı var," dedi.\n\n'
        'Can her sabah toprağı kontrol etti. Toprak kuruyunca su verdi. Bir hafta sonra küçük, yeşil bir filiz gördü. Can çok sevindi ve hemen dedesini çağırdı.',
    [
      Question('Can saksıya ne tohumu ekti?', ['Elma', 'Fasulye', 'Çiçek'], 1),
      Question('Can ilk başta neden üzüldü?', [
        'Saksı yere düşüp kırıldı',
        'Suyu bitti',
        'Filizi göremedi',
      ], 2),
      Question('Can toprağa ne zaman su verdi?', [
        'Toprak kuruyunca',
        'Her saat',
        'Her gün yatmadan önce',
      ], 0),
    ],
    words: {
      'saksı': 'İçinde bitki yetiştirilen kap',
      'filiz': 'Tohumdan yeni çıkan küçük bitki',
      'ertesi gün': 'Bir sonraki gün',
      'kontrol etmek': 'Bir şeye bakıp incelemek',
    },
    order: [
      'Can saksıya toprak koydu.',
      'Fasulye tohumunu bıraktı.',
      'Dedesi beklemesini söyledi.',
      'Küçük, yeşil bir filiz gördü.',
    ],
  ),
  ReadingText(
    'kedi-v1',
    1,
    'Pamuk Nerede?',
    'Elif okuldan eve geldi. Kedisi Pamuk kapıda yoktu. Elif koltuğun altına baktı. Pamuk orada da yoktu.\n\n'
        'Elif mutfağa gitti. Annesi çorba pişiriyordu. "Pamuk\'u gördün mü?" diye sordu. Annesi gülümsedi. "Sessizce dinle," dedi.\n\n'
        'Elif durdu ve dinledi. Çamaşır sepetinden bir ses geliyordu. Sepetin içine baktı. Pamuk, temiz havluların üstünde uyuyordu.',
    [
      Question('Pamuk kimdir?', ['Elif\'in annesi', 'Elif\'in kedisi', 'Elif\'in arkadaşı'], 1),
      Question('Annesi mutfakta ne yapıyordu?', [
        'Çorba pişiriyordu',
        'Kitap okuyordu',
        'Islak havluları yıkıyordu',
      ], 0),
      Question('Pamuk nerede uyuyordu?', [
        'Koltuğun altında',
        'Kapının önünde',
        'Çamaşır sepetinde',
      ], 2),
    ],
    words: {
      'sepet': 'İçine eşya konan örme kap',
      'havlu': 'Kurulanmak için kullanılan bez',
      'gülümsemek': 'Sessizce, hafifçe gülmek',
      'koltuk': 'Oturmak için kullanılan rahat eşya',
    },
    order: [
      'Elif okuldan eve geldi.',
      'Koltuğun altına baktı.',
      'Annesine Pamuk\'u sordu.',
      'Pamuk\'u sepette buldu.',
    ],
  ),
  ReadingText(
    'ay-v1',
    1,
    'Ay Nereye Gitti?',
    'Deniz her gece pencereden Ay\'a bakardı. Bir akşam gökyüzüne baktı. Ay görünmüyordu. Deniz şaşırdı.\n\n'
        'Ablasına koştu. "Ay kaybolmuş!" dedi. Ablası pencereye geldi. Gökyüzü bulutlarla kaplıydı. "Ay kaybolmadı. Bulutların arkasında," dedi.\n\n'
        'Biraz sonra rüzgâr esti. Bulutlar yavaşça uzaklaştı. Parlak Ay yeniden göründü. Deniz ona el salladı ve mutlu bir şekilde uyudu.',
    [
      Question('Deniz neden şaşırdı?', [
        'Ay görünmüyordu',
        'Yağmur yağıyordu',
        'Ablası uyuyordu',
      ], 0),
      Question('Ay neredeydi?', [
        'Denizin en derin yerinde',
        'Evin içinde',
        'Bulutların arkasında',
      ], 2),
      Question('Bulutlar nasıl uzaklaştı?', ['Güneş doğdu', 'Rüzgâr esti', 'Deniz el salladı'], 1),
    ],
    words: {
      'kaybolmak': 'Görünmez olmak, bulunamamak',
      'parlak': 'Işık saçan',
      'rüzgâr': 'Havanın esmesi',
      'uzaklaşmak': 'Daha uzağa gitmek',
    },
    order: [
      'Deniz Ay\'ı göremedi.',
      'Ablasına koştu.',
      'Rüzgâr bulutları götürdü.',
      'Deniz Ay\'a el salladı.',
    ],
  ),
  ReadingText(
    'ucurtma-v1',
    1,
    'Kırmızı Uçurtma',
    'Ece kırmızı bir uçurtma yaptı. Uçurtmanın uzun bir kuyruğu vardı. Ece onu tepeye götürdü.\n\n'
        'Uçurtmayı havaya attı. Uçurtma yere düştü. Ece bir daha denedi. Uçurtma yine düştü. Babası, "Rüzgârı bekleyelim," dedi.\n\n'
        'Biraz sonra ağaçların yaprakları sallandı. Rüzgâr çıkmıştı! Ece ipi sıkıca tuttu ve koştu. Uçurtma yükseldi. Kırmızı kuyruğu gökyüzünde dans ediyordu.',
    [
      Question('Uçurtma ne renkti?', ['Mavi', 'Sarı', 'Kırmızı'], 2),
      Question('Uçurtma ilk başta neden uçmadı?', [
        'Rüzgâr yoktu',
        'İpi kopmuştu',
        'Yağmur yağıyordu',
      ], 0),
      Question('Rüzgârın çıktığı nasıl anlaşıldı?', [
        'Babası pencereden seslendi',
        'Yapraklar sallandı',
        'Hava karardı',
      ], 1),
    ],
    words: {
      'tepe': 'Çevresinden yüksek yer',
      'yükselmek': 'Yukarı doğru çıkmak',
      'sallanmak': 'Bir o yana bir bu yana hareket etmek',
      'sıkıca': 'Gevşek olmadan, kuvvetle',
    },
    order: [
      'Ece uçurtma yaptı.',
      'Uçurtma yere düştü.',
      'Yapraklar sallandı.',
      'Uçurtma gökyüzüne yükseldi.',
    ],
  ),
  ReadingText(
    'kardan-v1',
    1,
    'Kardan Adamın Atkısı',
    'Gece çok kar yağdı. Sabah bahçe bembeyazdı. Ali ve Nur hemen dışarı çıktı.\n\n'
        'Önce büyük bir kar topu yaptılar. Üstüne küçük bir top koydular. Burnu için havuç, gözleri için iki düğme buldular. Nur, "Üşümesin!" dedi ve atkısını kardan adama taktı.\n\n'
        'Öğlen güneş açtı. Kardan adam yavaş yavaş eridi. Yerde havuç, düğmeler ve ıslak bir atkı kaldı. Ali güldü. "Yine kar yağınca yenisini yaparız," dedi.',
    [
      Question('Kardan adamın burnu neydi?', ['Düğme', 'Havuç', 'Taş'], 1),
      Question('Nur atkısını neden kardan adama taktı?', [
        'Üşümesin diye',
        'Islandığı için',
        'Atkıyı sevmediği için',
      ], 0),
      Question('Kardan adam neden eridi?', ['Ali onu devirdi', 'Gece oldu', 'Güneş açtı'], 2),
    ],
    words: {
      'atkı': 'Soğuktan korunmak için boyna sarılan örgü',
      'erimek': 'Isınıp suya dönüşmek',
      'düğme': 'Giysinin önünü kapatan küçük parça',
      'bembeyaz': 'Her yeri çok beyaz',
    },
    order: [
      'Gece kar yağdı.',
      'Çocuklar büyük bir kar topu yaptı.',
      'Nur atkısını taktı.',
      'Kardan adam eridi.',
    ],
  ),
  ReadingText(
    'saat-v1',
    1,
    'Duran Saat',
    'Duvarda eski bir saat vardı. Her gün tik tak diye ses çıkarırdı. Bir sabah Ayşe ses duymadı. Saat durmuştu.\n\n'
        'Ayşe anneannesine haber verdi. "Saat bozuldu!" dedi. Anneannesi gülümsedi. Çekmeceden küçük bir anahtar çıkardı. "Bozulmadı. Onu kurmayı unuttum," dedi.\n\n'
        'Anahtarı Ayşe\'ye verdi. Ayşe anahtarı saatin deliğine soktu ve yavaşça çevirdi. Tik tak, tik tak! Saat yeniden çalıştı. Artık onu her hafta Ayşe kuracaktı.',
    [
      Question('Ayşe saatin durduğunu nasıl anladı?', [
        'Ses duymadı',
        'Saat yere düştü',
        'Anneannesi söyledi',
      ], 0),
      Question('Anahtar neredeydi?', ['Duvarda', 'Ayşe\'nin cebinde', 'Çekmecede'], 2),
      Question('Saat neden durmuştu?', ['Kırılmıştı', 'Kurulmamıştı', 'Islanmıştı'], 1),
    ],
    words: {
      'çekmece': 'Dolabın ya da masanın çekilip açılan gözü',
      'anahtar': 'Kilit açmaya ya da saat kurmaya yarayan araç',
      'bozulmak': 'Çalışmaz hâle gelmek',
      'çevirmek': 'Döndürmek',
    },
    order: [
      'Ayşe saatin sesini duymadı.',
      'Anneannesine haber verdi.',
      'Anneannesi anahtarı çıkardı.',
      'Ayşe saati kurdu.',
    ],
  ),
  ReadingText(
    'orman-v1',
    2,
    'Ormanın Gizli Yaşamı',
    'Bir ormanda yürürken çoğunlukla ağaçları fark ederiz. Oysa toprağın altında ve dalların arasında, birbirine bağlı pek çok canlı yaşar.\n\n'
        'Ağaçların kökleri topraktan su ve mineral alır. Bazı mantarlar bu köklere tutunur. Mantarlar ağacın daha fazla su ve mineral almasına yardım eder. Ağaç da güneş ışığıyla ürettiği besinin bir bölümünü mantarla paylaşır. Böylece ikisi de kazançlı çıkar.\n\n'
        'Ormandaki yardımlaşma yalnızca toprağın altında değildir. Alakargalar kış için meşe palamutlarını toprağa gömer. Gömdükleri palamutların bazılarını geri almazlar. Bu palamutlardan bir kısmı baharda filizlenir ve yeni bir meşe ağacı büyümeye başlar.\n\n'
        'Yere düşen yapraklar da boşa gitmez. Solucanlar, böcekler ve gözle görülemeyecek kadar küçük canlılar yaprakları parçalar. Parçalanan yapraklar toprağı zenginleştirir. Bir sonraki yürüyüşünde yere de dikkatle bak: Ormanın en çalışkan canlıları ayaklarının altında olabilir.',
    [
      Question('Mantarlar ağaçlara nasıl yardım eder?', [
        'Yapraklarını temizleyerek',
        'Daha fazla su ve mineral almalarını sağlayarak',
        'Gövdelerini sarıp onları soğuktan ve rüzgârdan koruyarak',
        'Tohumlarını taşıyarak',
      ], 1),
      Question('Ağaç mantarla ne paylaşır?', [
        'Ürettiği besini',
        'Palamutlarını',
        'Yağmur suyunu',
        'Yapraklarını',
      ], 0),
      Question('Alakargalar yeni meşelerin büyümesine nasıl katkı sağlar?', [
        'Ağaçları sulayarak',
        'Böcekleri yiyerek',
        'Yere düşen yaprakları gagalarıyla parçalayarak',
        'Bazı palamutları gömdükleri yerde bırakarak',
      ], 3),
      Question('Metnin ana fikri nedir?', [
        'Bir ormanda yalnızca büyük ağaçlar önemlidir',
        'Kuşlar kışın ormandan ayrılır',
        'Ormandaki canlılar birbirine bağlıdır',
        'Mantarlar ağaçlara zarar verir',
      ], 2),
    ],
    words: {
      'kök': 'Bitkinin topraktan su alan bölümü',
      'palamut': 'Meşe ağacının meyvesi',
      'filizlenmek': 'Tohumdan yeni bitki çıkması',
      'zenginleştirmek': 'Daha verimli, daha dolu hâle getirmek',
    },
    order: [
      'Mantarlar köklere tutunup ağaca yardım eder.',
      'Ağaç besinini mantarla paylaşır.',
      'Alakargalar palamutları toprağa gömer.',
      'Küçük canlılar düşen yaprakları parçalar.',
    ],
  ),
  ReadingText(
    'harita-v1',
    2,
    'Dedemin Haritası',
    'Yaz tatilinin ilk günü Mert, dedesinin çalışma masasında eski bir harita buldu. Kâğıdın kenarları sararmıştı. Haritada köyün deresi, değirmen ve büyük bir çınar ağacı vardı. Çınarın yanına kırmızı kalemle küçük bir yıldız çizilmişti.\n\n'
        'Mert, kuzeni Zeynep\'i çağırdı. İkisi önce dereyi buldu, sonra kıyı boyunca yürüdü. Ancak haritadaki değirmen yerinde yoktu. Mert geri dönmek istedi. Zeynep ise yerdeki düzgün taşları gösterdi. "Değirmen yıkılmış olmalı. Bunlar onun duvarından kalmış," dedi.\n\n'
        'Taşların ilerisinde büyük çınarı gördüler. Ağacın kovuğunda teneke bir kutu vardı. Kutunun içinden altın değil, eski bir fotoğraf ve kısa bir not çıktı. Fotoğrafta iki çocuk çınarın önünde gülüyordu.\n\n'
        'Akşam kutuyu dedelerine götürdüler. Dedesi notu okuyunca gözleri doldu. "Bunu kardeşimle saklamıştık," dedi. "Bir gün yeniden bulacağımıza söz vermiştik." Mert o an, hazinenin neden parlamadığını anladı.',
    [
      Question('Kırmızı yıldız haritada neyin yanındaydı?', [
        'Derenin',
        'Çınar ağacının',
        'Değirmenin',
        'Köy evinin',
      ], 1),
      Question('Zeynep değirmenin yıkıldığını nasıl anladı?', [
        'Dedesi yola çıkmadan söylemişti',
        'Haritada yazıyordu',
        'Bir fotoğrafta gördü',
        'Yerdeki düzgün taşlardan',
      ], 3),
      Question('Kutunun içinde ne vardı?', [
        'Fotoğraf ve not',
        'Altın paralar',
        'Başka bir harita',
        'Kırmızı bir kalem',
      ], 0),
      Question('Dedenin gözleri neden dolmuş olabilir?', [
        'Çok sevdiği haritası yolda yırtıldığı için',
        'Çocuklar geç kaldığı için',
        'Kardeşiyle anısını hatırladığı için',
        'Kutu boş olduğu için',
      ], 2),
    ],
    words: {
      'sararmak': 'Zamanla rengi sarıya dönmek',
      'kovuk': 'Ağaç gövdesindeki oyuk',
      'teneke': 'Kutu yapımında kullanılan ince metal',
      'kıyı': 'Suyun karayla birleştiği yer',
    },
    order: [
      'Mert eski bir harita buldu.',
      'Zeynep değirmenin taşlarını gösterdi.',
      'Ağacın kovuğunda bir kutu buldular.',
      'Dedesi notu okuyup duygulandı.',
    ],
  ),
  ReadingText(
    'yildiz-v1',
    2,
    'Yön Gösteren Yıldız',
    'Pusulanın bulunmadığı çağlarda denizciler geceleri yollarını nasıl buluyordu? Yardımcılarından biri gökyüzüydü. Kuzey Yarım Küre\'de yaşayanlar için Kutup Yıldızı, kuzeyi gösteren güvenilir bir işaretti.\n\n'
        'Gece boyunca yıldızlar gökyüzünde yer değiştiriyormuş gibi görünür. Bunun nedeni Dünya\'nın kendi çevresinde dönmesidir. Kutup Yıldızı ise Dünya\'nın dönme ekseninin kuzey ucunun gösterdiği noktaya çok yakındır. Bu yüzden neredeyse hiç kıpırdamaz.\n\n'
        'Çoğu insan onun gökyüzünün en parlak yıldızı olduğunu sanır. Bu doğru değildir; ondan daha parlak birçok yıldız vardır. Onu bulmak için önce cezveye benzeyen Büyük Ayı yıldız grubu aranır. Cezvenin ucundaki iki yıldızdan geçen çizgi uzatılınca Kutup Yıldızı\'na ulaşılır.\n\n'
        'Bugün telefonlarımız bize yolu gösteriyor. Yine de açık bir gecede başını kaldırıp kuzeyi kendin bulmak, çok eski bir bilgiyi yeniden kullanmak demektir.',
    [
      Question('Yıldızlar gece boyunca neden yer değiştiriyor gibi görünür?', [
        'Rüzgâr estiği için',
        'Dünya kendi çevresinde döndüğü için',
        'Bulutlar onları gökyüzünde sürüklediği için',
        'Ay onları çektiği için',
      ], 1),
      Question('Kutup Yıldızı hakkında hangisi doğrudur?', [
        'Gökyüzünün en parlak yıldızıdır',
        'Yalnızca gündüz görünür',
        'Her gece başka yöndedir',
        'Neredeyse hiç kıpırdamaz',
      ], 3),
      Question('Kutup Yıldızı\'nı bulmak için önce ne aranır?', [
        'Büyük Ayı',
        'Ay',
        'Güneş',
        'Pusula',
      ], 0),
      Question('Son paragrafta yazar ne demek istiyor?', [
        'Telefonlar yön gösteremez',
        'Geceleri tek başına dışarı çıkılmamalıdır',
        'Eski bilgiler bugün de değerlidir',
        'Yıldızlar artık görünmüyor',
      ], 2),
    ],
    words: {
      'pusula': 'Yön bulmaya yarayan araç',
      'eksen': 'Bir cismin çevresinde döndüğü düşünülen çizgi',
      'güvenilir': 'İnanılıp dayanılabilen',
      'çağ': 'Geçmişte uzun bir zaman dönemi',
    },
    order: [
      'Denizcilerin yıldızlardan yararlandığı anlatılır.',
      'Kutup Yıldızı\'nın neden kıpırdamadığı açıklanır.',
      'Yıldızın nasıl bulunacağı tarif edilir.',
      'Bugün telefon kullandığımız söylenir.',
    ],
  ),
  ReadingText(
    'ruzgar-v1',
    2,
    'Rüzgâr Nereden Gelir?',
    'Rüzgârı göremeyiz ama yaptıklarını görürüz: Yapraklar hışırdar, çamaşırlar dalgalanır, bulutlar yer değiştirir. Peki hava neden hareket eder?\n\n'
        'Güneş yeryüzünün her yerini aynı ölçüde ısıtmaz. Yazın kumsalda yürürken kumun ayağını yaktığını, denizin ise serin kaldığını fark edersin. Sıcak karanın üstündeki hava ısınır ve yükselir. Denizin üstündeki serin hava da onun yerine doğru ilerler. Yüzünde hissettiğin tatlı esinti budur.\n\n'
        'Bitkilerin bir bölümü rüzgârdan ustaca yararlanır. Karahindibanın tohumları, küçük şemsiyelere benzeyen tüyler taşır. Hafif bir esinti bile onları havalandırabilir. Böylece tohumlar ana bitkiden uzakta, yeni bir yerde filizlenme şansı bulur.\n\n'
        'İnsanlar da rüzgârı çok eskiden beri kullanır. Yelkenliler onunla yol almış, yel değirmenleri onunla tahıl öğütmüştür. Bugün dev rüzgâr türbinleri aynı gücü elektriğe dönüştürüyor.',
    [
      Question('Yazın denizden karaya doğru esintinin nedeni nedir?', [
        'Büyük dalgaların kıyıya çarparken havayı karaya doğru itmesi',
        'Bulutların alçalması',
        'Isınan havanın yükselmesi ve yerine serin havanın gelmesi',
        'Kumun soğuması',
      ], 2),
      Question('Karahindiba tohumları neye benzetilmiştir?', [
        'Küçük şemsiyelere',
        'Yelkenlilere',
        'Bulutlara',
        'Değirmenlere',
      ], 0),
      Question('Tohumların uzağa taşınması bitkiye ne sağlar?', [
        'Daha çabuk kurumasını',
        'Yeni yerlerde büyüme şansını',
        'Yaz boyunca güneşten korunmasını',
        'Renginin değişmesini',
      ], 1),
      Question('Metnin son paragrafı neyi anlatır?', [
        'Rüzgârın zararlarını',
        'Elektriğin ilk kez nasıl bulunduğunu ve yayıldığını',
        'Yelkenlilerin yapımını',
        'İnsanların rüzgârdan nasıl yararlandığını',
      ], 3),
    ],
    words: {
      'esinti': 'Hafif rüzgâr',
      'tahıl': 'Buğday, arpa gibi taneli bitkiler',
      'öğütmek': 'Taneleri ezip un hâline getirmek',
      'hışırdamak': 'Yaprak ya da kâğıt gibi ses çıkarmak',
    },
    order: [
      'Rüzgârın görünmediği ama fark edildiği söylenir.',
      'Sıcak havanın yükseldiği açıklanır.',
      'Karahindiba tohumlarının uçuşu anlatılır.',
      'İnsanların rüzgârı kullanması anlatılır.',
    ],
  ),
  ReadingText(
    'penguen-v1',
    2,
    'Penguenlerin Nöbeti',
    'Antarktika\'da kış, dünyanın en zorlu mevsimlerinden biridir. Güneş haftalarca görünmez, rüzgâr kar tanelerini savurur. Canlıların çoğu bu dönemde kıyıdan uzaklaşır. İmparator penguenler ise tam da bu zamanda yavru büyütmeye başlar.\n\n'
        'Dişi penguen tek bir yumurta bırakır ve beslenmek için denize gider. Yumurtaya baba bakar. Onu ayaklarının üstünde tutar, karnındaki kalın deri kıvrımıyla örter. Yumurta buza değerse çok kısa sürede donabilir. Baba yaklaşık iki ay boyunca hiçbir şey yemeden bekler.\n\n'
        'Babalar soğuğa tek başına karşı koymaz. Yüzlercesi yan yana gelip sıkışık bir küme oluşturur. Kümenin ortası sıcak, kenarı ise çok soğuktur. Penguenler küçük adımlarla sürekli yer değiştirir. Böylece dışarıda kalanlar da zamanla içeriye girip ısınır.\n\n'
        'Yavrular yumurtadan çıkarken anneler denizden döner. Binlerce penguenin arasında eşlerini seslerinden tanırlar. Artık karnını doyurma sırası babadadır.',
    [
      Question('Yumurtaya kim bakar?', [
        'Dişi penguen',
        'Genç penguenler',
        'Bütün küme',
        'Baba penguen',
      ], 3),
      Question('Yumurta neden ayakların üstünde tutulur?', [
        'Daha iyi görünsün diye',
        'Buza değip donmasın diye',
        'Kuşlar görüp kaçırmasın diye',
        'Kolay taşınsın diye',
      ], 1),
      Question('Penguenler kümede neden yer değiştirir?', [
        'Herkes ısınabilsin diye',
        'Yiyecek bulmak için',
        'Yarış yapmak için',
        'Uyumamak için',
      ], 0),
      Question('Bu metinden en iyi hangi sonuç çıkarılır?', [
        'Penguenler soğuktan etkilenmez',
        'Her penguen kışın kümeden ayrılınca çok daha kolay ısınır',
        'Dayanışma zor koşullarda hayatta kalmayı kolaylaştırır',
        'Antarktika\'da yaz yoktur',
      ], 2),
    ],
    words: {
      'küme': 'Bir araya gelmiş topluluk',
      'kıvrım': 'Kat kat duran bölüm',
      'savurmak': 'Havaya atıp dağıtmak',
      'zorlu': 'Güçlüklerle dolu',
    },
    order: [
      'Antarktika\'nın kışı tanıtılır.',
      'Dişi yumurtayı bırakıp denize gider.',
      'Babalar küme olup ısınır.',
      'Anneler denizden döner.',
    ],
  ),
  ReadingText(
    'zaman-v1',
    2,
    'Zamanı Yakalamak',
    'Bugün saatin kaç olduğunu öğrenmek için bir ekrana bakmak yeterli. Binlerce yıl önce ise insanlar zamanı gökyüzünden okurdu. Yere dikilen bir çubuğun gölgesi gün boyunca yer değiştirir. Bu gölgeyi izleyerek çalışan araca güneş saati denir.\n\n'
        'Güneş saatinin önemli bir kusuru vardı: Geceleri ve bulutlu günlerde işe yaramazdı. Bu yüzden su saatleri yapıldı. Bir kaptan diğerine düzenli akan su, geçen süreyi gösteriyordu. Ancak çok soğuk havada su donabiliyordu.\n\n'
        'Kum saatinde ise donacak su yoktu. Kum, iki cam bölmeyi birleştiren dar boğazdan akardı. Sarsıntıdan da az etkilendiği için gemilerde kullanıldı. Yine de biri onu sürekli izlemeli ve kum bitince ters çevirmeliydi.\n\n'
        'On yedinci yüzyılda sarkaçlı saatler yapıldı. Sarkacın düzenli salınımı, zamanı öncekilerden çok daha doğru ölçmeyi sağladı. Her yeni saat, bir öncekinin eksiğini gidermeye çalışan meraklı insanların eseriydi.',
    [
      Question('Güneş saati neye bakılarak okunur?', [
        'Gölgenin yerine',
        'Suyun rengine',
        'Kumun miktarına',
        'Yıldızların parlaklığına',
      ], 0),
      Question('Su saatinin sorunu neydi?', [
        'Çok ses çıkarması',
        'Yalnızca güneşli günlerde çalışması',
        'Çok soğukta suyun donabilmesi',
        'Gölge istemesi',
      ], 2),
      Question('Kum saati neden gemilere uygundu?', [
        'Çok büyük olduğu için',
        'Sarsıntıdan az etkilendiği için',
        'Kendi kendine döndüğü için',
        'Geceleri parladığı için',
      ], 1),
      Question('Metnin ana fikri nedir?', [
        'Eski saatler daha güzeldi',
        'Saatler gemilerde bulundu',
        'Eski saatlerin hepsi bugünkü saatlerden daha doğru çalışırdı',
        'Yeni buluşlar önceki araçların eksiklerini gidermeye çalışır',
      ], 3),
    ],
    words: {
      'kusur': 'Eksiklik, hata',
      'sarsıntı': 'Birden ve güçlü biçimde sallanma',
      'sarkaç': 'Asılı durup düzenli sallanan ağırlık',
      'bölme': 'Bir şeyin ayrılmış parçalarından her biri',
    },
    order: [
      'Güneş saatinin çalışması anlatılır.',
      'Su saatinin yapılma nedeni açıklanır.',
      'Kum saatinin gemilerde kullanıldığı söylenir.',
      'Sarkaçlı saatten söz edilir.',
    ],
  ),
  ReadingText(
    'uyku-v1',
    3,
    'Uyurken Çalışan Beyin',
    'Uykuyu çoğu zaman günün boşa geçen bölümü gibi düşünürüz. Vücut hareketsizdir, gözler kapalıdır ve dışarıdan bakıldığında hiçbir şey olmuyor gibidir. Oysa uyku sırasında beyin etkin kalır ve gün içinde edinilen bilgilerin işlenmesinde önemli bir rol oynar.\n\n'
        'Öğrendiğimiz bir bilgi ilk anda kırılgandır; kolayca unutulabilir veya başka bilgilerle karışabilir. Araştırmalar, uykunun bazı anıların güçlenmesine katkıda bulunduğunu gösteriyor. Bu nedenle sınavdan önceki gece hiç uyumadan çalışmak, kazanılan birkaç saate karşılık hatırlamayı ve dikkati zorlaştırabilir.\n\n'
        'Uyku tek bir düz çizgi gibi ilerlemez. Gece boyunca farklı evrelerden oluşan döngüler birbirini izler. Derin uyku gecenin ilk yarısında daha fazla yer tutarken rüyaların yoğun olduğu REM evresi sabaha doğru uzar. Uykuyu birkaç saat kısaltmak, bu yüzden bütün evreleri aynı oranda azaltmaz.\n\n'
        'Elbette uyku, çalışmanın yerine geçmez: Hiç karşılaşmadığımız bir konuyu uyuyarak öğrenemeyiz. Daha makul olan, çalışmayı günlere yaymak ve düzenli uyumaktır. İyi bir gece uykusu, öğrenmeye verilen bir ara olmaktan çok, öğrenmenin sessiz devamı sayılabilir.',
    [
      Question('Metne göre yeni öğrenilen bir bilgi ilk anda nasıldır?', [
        'Kalıcıdır',
        'Kırılgandır',
        'Değiştirilemez',
        'Yalnızca rüyada hatırlanır',
      ], 1),
      Question('REM evresi gecenin hangi bölümünde uzar?', [
        'İlk saatinde',
        'Derin uykudan hemen önce',
        'Sabaha doğru',
        'Her bölümünde eşittir',
      ], 2),
      Question('Yazar sınavdan önce uykusuz çalışmayı neden sorunlu bulur?', [
        'Hatırlamayı ve dikkati zorlaştırabildiği için',
        'Çalışmak her zaman gereksiz olduğu için',
        'Sınavların çoğu sabah erken saatte yapıldığı için',
        'Rüya görmeyi artırdığı için',
      ], 0),
      Question('Yazarın temel görüşü hangisidir?', [
        'Uyku çalışmanın yerini tutar',
        'Uyku sırasında beyin tamamen durur',
        'Derin uyku gereksizdir',
        'Uyku öğrenme sürecini destekler',
      ], 3),
    ],
    words: {
      'evre': 'Bir sürecin bölümlerinden her biri',
      'kırılgan': 'Kolayca bozulabilen',
      'döngü': 'Belli bir sırayla yinelenen süreç',
      'makul': 'Akla uygun, ölçülü',
    },
    order: [
      'Uykunun boşa geçen zaman sanıldığı söylenir.',
      'Uykunun bazı anıları güçlendirdiği anlatılır.',
      'Uykunun evreleri açıklanır.',
      'Çalışmayı günlere yaymak önerilir.',
    ],
  ),
  ReadingText(
    'sehir-v1',
    3,
    'Sessiz Sokak Deneyi',
    'Küçük bir kentin belediyesi, çarşıdaki en kalabalık sokağı bir aylığına araç trafiğine kapatmaya karar verdi. Amaç, gürültüyü azaltmak ve yayalara daha geniş bir alan açmaktı. Karar duyurulduğunda esnafın bir bölümü itiraz etti. Onlara göre müşteriler dükkânların önüne arabayla gelemezse alışveriş azalacaktı.\n\n'
        'İlk hafta kaygılar haklı görünüyordu. Alışkanlıkları bozulan sürücüler çevredeki sokaklarda sıkışıklık yarattı, bazı dükkânlar daha az satış yaptı. Belediye uygulamadan vazgeçmek yerine sokağın iki ucuna yönlendirme tabelaları koydu, yük araçlarına da sabah erken saatlerde giriş izni verdi.\n\n'
        'Üçüncü haftada görüntü değişti. Aileler sokakta daha uzun kalıyor, kafeler dışarıya masa koyuyordu. Yine de herkes aynı ölçüde memnun değildi: Kafelerin geliri artarken ağır ürün satan bir mobilyacı müşteri kaybettiğini söylüyordu.\n\n'
        'Ayın sonunda belediye tek bir "başarılı" ya da "başarısız" sonucu açıklamadı. Bunun yerine ölçümleri ve şikâyetleri birlikte yayımladı, sokağın yalnızca hafta sonları kapatılmasını önerdi. Deney, bir kararın değerinin sadece kimlere yaradığına değil, kimleri zorladığına da bakılarak anlaşılabileceğini gösterdi.',
    [
      Question('Esnafın bir bölümü karara neden itiraz etti?', [
        'Gürültünün artacağını düşündüğü için',
        'Sokağın bakım masrafını ödemek istemediği için',
        'Müşteri kaybedeceğinden kaygılandığı için',
        'Tabelaları beğenmediği için',
      ], 2),
      Question('Belediye ilk haftadaki sorunlara nasıl karşılık verdi?', [
        'Uygulamada düzenleme yaparak',
        'Deneyi hemen bitirerek',
        'Dükkânları kapatarak',
        'Şikâyetleri gizleyerek',
      ], 0),
      Question('Mobilyacı örneği metinde neyi göstermek için verilmiştir?', [
        'Kafelerin zarar ettiğini',
        'Kararın herkesi aynı biçimde etkilemediğini',
        'Mobilya fiyatlarının kafelerden çok arttığını',
        'Sokağın küçük olduğunu',
      ], 1),
      Question('Metinden hangi sonuç çıkarılabilir?', [
        'Her sokak trafiğe kapatılmalıdır',
        'Deneyler zaman kaybıdır',
        'Esnafın itiraz ettiği hiçbir karar uygulanmamalıdır',
        'Kararlar farklı etkileriyle birlikte değerlendirilmelidir',
      ], 3),
    ],
    words: {
      'esnaf': 'Küçük ölçekli ticaret ya da zanaatla uğraşanlar',
      'itiraz etmek': 'Bir karara karşı çıkmak',
      'uygulama': 'Bir kararı hayata geçirme işi',
      'yaya': 'Yürüyerek giden kişi',
    },
    order: [
      'Belediye sokağı araçlara kapatma kararı aldı.',
      'Çevre sokaklarda sıkışıklık oldu.',
      'Kafeler dışarıya masa koydu.',
      'Sokağın hafta sonları kapatılması önerildi.',
    ],
  ),
  ReadingText(
    'isik-v1',
    3,
    'Karanlığı Kaybetmek',
    'Büyük bir kentte gece gökyüzüne bakan biri çoğu zaman yalnızca birkaç yıldız görür. Yıldızlar sönmemiştir; kentin ışıkları gökyüzünü aydınlattığı için silik olanlar seçilemez. İnsan kaynaklı gereksiz ya da yanlış yönlendirilmiş ışığın yarattığı bu duruma ışık kirliliği denir.\n\n'
        'Sorun yalnızca gökbilimcileri ilgilendirmez. Geceleri göç eden bazı kuşlar parlak yapılara yönelip yollarını şaşırabilir. Kumsalda yumurtadan çıkan deniz kaplumbağası yavruları da doğal koşullarda daha aydınlık olan deniz ufkuna ilerler. Kıyıdaki lambalar onları denizin ters yönüne çekebilir.\n\n'
        'Aydınlatmadan bütünüyle vazgeçmek gerçekçi değildir, çünkü ışık hareket etmeyi kolaylaştırır ve insanlara güven verir. Ancak daha çok ışık her zaman daha iyi görmek anlamına gelmez. Göze doğrudan gelen güçlü bir lamba, çevresindeki karanlık alanları fark etmeyi zorlaştırabilir.\n\n'
        'Çözümlerin bir bölümü şaşırtıcı ölçüde basittir: Işığı yere yöneltmek, gereğinden parlak lamba kullanmamak ve ihtiyaç olmadığında söndürmek. Başka birçok kirlilik türünün tersine, fazla ışık kaynağı kapatıldığında ortamda birikip kalmaz.',
    [
      Question('Kentte az yıldız görülmesinin nedeni nedir?', [
        'Yıldızların sönmesi',
        'Kent ışıklarının gökyüzünü aydınlatması',
        'Yüksek binaların gökyüzünü tamamen kapatması',
        'Ay\'ın uzaklaşması',
      ], 1),
      Question('Kıyıdaki lambalar kaplumbağa yavrularını nasıl etkileyebilir?', [
        'Daha hızlı büyütür',
        'Yumurtada tutar',
        'Denizin ters yönüne çeker',
        'Uyutur',
      ], 2),
      Question('Yazarın aydınlatma konusundaki tutumu hangisidir?', [
        'Ölçülü ve doğru kullanılmalıdır',
        'Tamamen yasaklanmalıdır',
        'Olabildiğince artırılmalıdır',
        'Yalnızca kıyılarda kullanılmalıdır',
      ], 0),
      Question('Işık kirliliğini birçok kirlilikten ayıran özellik nedir?', [
        'Canlıları etkilememesi',
        'Yalnızca küçük köylerde ve kıyılarda görülmesi',
        'Ölçülememesi',
        'Kaynak kapatılınca birikip kalmaması',
      ], 3),
    ],
    words: {
      'silik': 'Belirsiz, zor seçilen',
      'göç etmek': 'Mevsime göre başka bir bölgeye gitmek',
      'ufuk': 'Gökle yerin birleşiyor gibi göründüğü çizgi',
      'yöneltmek': 'Belli bir tarafa doğru çevirmek',
    },
    order: [
      'Işık kirliliğinin ne olduğu açıklanır.',
      'Kuşların ve kaplumbağaların etkilenmesi anlatılır.',
      'Fazla ışığın görmeyi zorlaştırabileceği söylenir.',
      'Basit çözümler sıralanır.',
    ],
  ),
  ReadingText(
    'turbin-v1',
    3,
    'Rüzgârla Pazarlık',
    'Bir tepeye dizilmiş rüzgâr türbinleri uzaktan ağır ağır dönüyor gibi görünür. Oysa büyük bir türbinin kanat ucu, saatte iki yüz kilometreyi aşan bir hızla hareket edebilir. Kanatların topladığı enerji bir üretece aktarılır ve elektriğe dönüşür.\n\n'
        'Rüzgârın hızı bu işte belirleyicidir. Hız iki katına çıktığında rüzgârın taşıdığı güç iki değil, yaklaşık sekiz katına çıkar. Bu nedenle türbinin nereye kurulacağı, kaç tane kurulacağı kadar önemlidir. Buna karşılık fırtınada türbinler, zarar görmemek için durdurulur.\n\n'
        'Rüzgârın en büyük üstünlüğü, elektrik üretirken yakıt tüketmemesidir. En büyük zorluğu ise istendiği anda esmemesidir. Elektrik şebekesinde üretimle tüketimin her an dengede tutulması gerekir. Rüzgâr dindiğinde açığı depolanan enerji ya da başka santraller kapatır.\n\n'
        'Türbinlerin çevreye etkisi de yok sayılamaz. Yanlış yere kurulan bir türbin kuşların ve yarasaların yolunu kesebilir, yakındaki insanları gürültüsüyle rahatsız edebilir. Dolayısıyla soru yalnızca "Rüzgâr enerjisi iyi mi?" değil, "Nerede, nasıl ve neyle birlikte?" olmalıdır.',
    [
      Question('Rüzgârın hızı iki katına çıkınca taşıdığı güç ne olur?', [
        'Değişmez',
        'İki katına çıkar',
        'Dört katına çıkar',
        'Yaklaşık sekiz katına çıkar',
      ], 3),
      Question('Türbinler fırtınada neden durdurulur?', [
        'Zarar görmemeleri için',
        'Elektrik gerekmediği için',
        'Rüzgâr yetersiz olduğu için',
        'Kuşlar uyuduğu için',
      ], 0),
      Question('Metne göre rüzgâr enerjisinin en büyük zorluğu nedir?', [
        'Çok yakıt tüketmesi',
        'İstendiği anda esmemesi',
        'Yalnızca denizde kullanılması',
        'Depolanamayacak kadar az olması',
      ], 1),
      Question('Yazarın yaklaşımı nasıldır?', [
        'Türbinlere bütünüyle karşıdır',
        'Sorunlardan hiç söz etmeden türbinleri över',
        'Yararları ve sorunları birlikte değerlendirir',
        'Yalnızca maliyetle ilgilenir',
      ], 2),
    ],
    words: {
      'şebeke': 'Birbirine bağlı hatlardan oluşan dağıtım ağı',
      'santral': 'Elektrik üretilen tesis',
      'belirleyici': 'Sonucu en çok etkileyen',
      'tüketim': 'Kullanıp harcama',
    },
    order: [
      'Türbin kanatlarının hızı anlatılır.',
      'Rüzgâr hızının güce etkisi açıklanır.',
      'Üretim ve tüketim dengesinden söz edilir.',
      'Kuşlara ve insanlara etkisi tartışılır.',
    ],
  ),
  ReadingText(
    'buz-v1',
    3,
    'Buzun Hafızası',
    'Antarktika\'nın ortasına yağan kar, yazın bile erimez. Her yıl yağan kar bir öncekinin üstüne birikir ve alttaki katmanları sıkıştırır. Kar taneleri zamanla buza dönüşürken aralarındaki havanın bir bölümü de küçük kabarcıklar hâlinde hapsolur.\n\n'
        'Bilim insanları bu buzu özel matkaplarla delerek uzun silindirler çıkarır. Buz karotu denen bu örneklerde derine inmek, geçmişe gitmek demektir. Antarktika\'dan çıkarılan karotlar sayesinde yaklaşık sekiz yüz bin yıl öncesinin havası incelenebilmiştir.\n\n'
        'Kabarcıklar, o dönemde atmosferde ne kadar karbondioksit bulunduğunu doğrudan ölçmeyi sağlar. Buzun kimyasal yapısı sıcaklık hakkında ipuçları verir. İnce bir kül tabakası ise çok uzaklardaki bir yanardağ patlamasının izi olabilir.\n\n'
        'Bu arşivin okunması sabır ister. Örnekler erimeden taşınmalı, dışarıdaki havayla karışmamalıdır. Elde edilen sonuçlar ayrıca başka yerlerden alınan karotlarla karşılaştırılır. Tek bir buz parçası ilginç bir hikâye anlatır; aynı hikâyeyi birçok parça anlattığında ise elimizde güçlü bir kanıt olur.',
    [
      Question('Buz kabarcıklarının içinde ne bulunur?', [
        'Deniz suyu',
        'Yanardağ külü',
        'Geçmişten kalan hava',
        'Taze kar',
      ], 2),
      Question('Derindeki buz yüzeydekine göre nasıldır?', [
        'Daha eskidir',
        'Daha yenidir',
        'Daha sıcaktır',
        'Aynı yaştadır',
      ], 0),
      Question('Kül tabakası neyin göstergesi olabilir?', [
        'Bir orman yolunun',
        'Bir yanardağ patlamasının',
        'Bölgede yaşamış bir deniz canlısının',
        'Bir matkap arızasının',
      ], 1),
      Question('Sonuçlar neden başka karotlarla karşılaştırılır?', [
        'Daha hızlı erisin diye',
        'Örnekler güzel görünsün diye',
        'Maliyet artsın diye',
        'Kanıt güçlensin diye',
      ], 3),
    ],
    words: {
      'katman': 'Üst üste duran tabakalardan her biri',
      'atmosfer': 'Dünya\'yı saran hava',
      'arşiv': 'Geçmişe ait kayıtların saklandığı yer',
      'kanıt': 'Bir şeyin doğru olduğunu gösteren bulgu',
    },
    order: [
      'Karın buza dönüşmesi anlatılır.',
      'Buzun matkapla çıkarılması anlatılır.',
      'Kabarcıkların neyi gösterdiği açıklanır.',
      'Sonuçların karşılaştırılması gerektiği söylenir.',
    ],
  ),
  ReadingText(
    'kule-v1',
    3,
    'Saat Kulesi',
    'Kasabanın saat kulesi kırk yıldır beş dakika geri kalıyordu. Bunu herkes biliyor, kimse önemsemiyordu. Fırıncı dükkânını ona göre açıyor, öğrenciler derse ona göre koşuyordu. Kasabalılar bu farka kendi aralarında "bizim beş dakikamız" diyordu.\n\n'
        'Yeni gelen saat ustası Selin, kuleye çıkınca arızayı hemen buldu: Aşınmış küçük bir dişli. Bir öğleden sonra onu değiştirdi ve saati doğru zamana ayarladı. Teşekkür bekliyordu. Ertesi sabah ise fırının önünde kapalı kapıya bakan bir kalabalık vardı, okul zili boş bahçede çalmıştı.\n\n'
        'Belediye toplantısında kimileri eski saatin geri getirilmesini istedi. Selin onları sonuna kadar dinledi. "Yanlış bir saati düzelttim," dedi, "ama onun çevresinde kurulmuş bir düzen olduğunu size sormayı unuttum."\n\n'
        'Sonunda bir yol buldular. Kule doğru zamanı gösterecekti; fakat her akşam, gün biterken çanı beş dakika geç çalacaktı. Yabancılar bunu bir hata sandı. Kasabalılar ise çanı duyduklarında başlarını kaldırıp gülümsedi.',
    [
      Question('Saatin geri kalmasına ne yol açıyordu?', [
        'Güçlü rüzgâr',
        'Aşınmış bir dişli',
        'Fırıncının isteği',
        'Çanın ağırlığı',
      ], 1),
      Question('Onarımın ertesi sabahı neden karışıklık çıktı?', [
        'Kule yıkıldığı için',
        'Selin kasabadan ayrıldığı için',
        'Okul haber verilmeden bir günlüğüne tatil edildiği için',
        'Herkes düzenini eski saate göre kurduğu için',
      ], 3),
      Question('Selin toplantıda neyi kabul etti?', [
        'Değişiklikten önce insanlara sormadığını',
        'Saati onarırken önemli bir parçayı kırdığını',
        'Dişliyi kaybettiğini',
        'Kasabayı sevmediğini',
      ], 0),
      Question('Çanın geç çalması kasabalılar için ne anlam taşıyordu?', [
        'Yeni bir arızayı',
        'Okulda derslerin başladığını bildiren bir işareti',
        'Ortak geçmişlerinden bir hatırayı',
        'Yabancılara bir uyarıyı',
      ], 2),
    ],
    words: {
      'aşınmak': 'Kullanıla kullanıla incelmek, yıpranmak',
      'dişli': 'Kenarındaki çıkıntılarla başka bir çarkı döndüren parça',
      'arıza': 'Çalışmayı aksatan bozukluk',
      'önemsemek': 'Değer verip üzerinde durmak',
    },
    order: [
      'Kasabalılar geri kalan saate alışmıştı.',
      'Selin dişliyi değiştirdi.',
      'Belediyede toplantı yapıldı.',
      'Çanın beş dakika geç çalmasına karar verildi.',
    ],
  ),
  ...moreTexts,
];
