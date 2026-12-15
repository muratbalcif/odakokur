import 'texts.dart';

// Günlük antrenman metinleri; haritada yer almazlar, bu yüzden oyun içerikleri yoktur.
// Taslak içerik: yayından önce eğitim uzmanı incelemesi gerekir.
const moreTexts = [
  // Seviye 1
  ReadingText(
    'yagmur-v1',
    1,
    'Yağmurlu Gün',
    '''Elif sabah erkenden uyandı. Bugün parka gidecekti. Perdeyi açınca yüzü asıldı. Dışarıda yağmur yağıyordu.

Annesi, "Yağmur dinene kadar evde oynayalım," dedi. Elif eski gazeteleri buldu. Gazetelerden üç küçük gemi yaptı. Gemilerden birini kırmızıya boyadı.

Öğleden sonra yağmur durdu. Elif çizmelerini giydi ve annesiyle bahçeye çıktı. Yolun kenarında büyük bir su birikintisi vardı. Elif gemilerini suya bıraktı. Hafif bir rüzgâr esti. Kırmızı gemi öne geçti ve karşı kıyıya ilk o ulaştı.

Elif güldü. "İyi ki yağmur yağmış," dedi. "Yoksa gemilerimi yüzdüremezdim." O gece yatağına yatınca yine yağmur yağmasını diledi.''',
    [
      Question('Elif sabah neden üzüldü?', [
        'Gemileri kaybolmuştu',
        'Yağmur yağıyordu',
        'Annesi evde yoktu',
      ], 1),
      Question('Elif gemileri hangi malzemeyle yaptı?', [
        'Eski gazeteyle',
        'İnce tahtalarla',
        'Kuru yapraklarla',
      ], 0),
      Question('Elif günün sonunda yağmur için ne düşündü?', [
        'Bir daha yağmasın istedi',
        'Yağmurdan korktu',
        'Yağdığına sevindi',
      ], 2),
    ],
  ),
  ReadingText(
    'karinca-v1',
    1,
    'Çalışkan Karıncalar',
    '''Ali bahçede oturuyordu. Elindeki ekmekten bir parça yere düştü. Biraz sonra küçük bir karınca geldi. Ekmeğin çevresinde dolaştı, sonra hızla uzaklaştı.

Ali merak etti ve bekledi. Çok geçmeden karınca geri döndü. Bu kez yalnız değildi. Arkasında uzun bir karınca sırası vardı.

Karıncalar yürürken yere koku bırakır. Arkadaşları bu kokuyu izler ve yiyeceği bulur. Böylece yollarını kaybetmezler.

Ekmek parçası karıncalar için çok büyüktü. Bir karınca onu tek başına taşıyamadı. Sonra birçok karınca ekmeği birlikte tuttu. Ekmek yavaş yavaş yuvaya doğru gitti.

Ali onları uzun süre izledi. Akşam babasına, "Karıncalar küçük ama birlikte çok güçlü," dedi.''',
    [
      Question('Karıncalar yiyeceğin yolunu nasıl bulur?', [
        'Kuşları izleyerek',
        'Yerdeki kokuyu izleyerek',
        'Güneşe bakarak',
      ], 1),
      Question('İlk karınca uzaklaşınca ne oldu?', [
        'Arkadaşlarıyla geri döndü',
        'Bir daha gelmedi',
        'Ali onu yakaladı',
      ], 0),
      Question('Bu metin en çok neyi anlatıyor?', [
        'Ekmek yapmayı',
        'Bahçeyi temiz tutmanın önemini',
        'Birlikte çalışmanın gücünü',
      ], 2),
    ],
  ),
  ReadingText(
    'fener-v1',
    1,
    'Işıklar Sönünce',
    '''Akşam yemeğinden sonra evin ışıkları birden söndü. Ece biraz korktu ve ağabeyi Mert'in elini tuttu. Pencereden baktılar. Sokaktaki bütün evler karanlıktı.

Babası çekmeceden bir el feneri çıkardı. Feneri yakınca odanın duvarı aydınlandı. Mert ellerini ışığın önünde birleştirdi. Duvarda kocaman bir kuş belirdi.

Ece çok şaşırdı. O da ellerini kaldırdı. Parmaklarını oynatınca duvarda uzun kulaklı bir tavşan zıpladı. Sonra birlikte bir masal uydurdular. Masalda kuş, kaybolan tavşana evinin yolunu gösterdi.

Tam masal biterken ışıklar geri geldi. Babası feneri kapatmak istedi. Ece, "Biraz daha karanlıkta kalalım," dedi. Artık hiç korkmuyordu.''',
    [
      Question('Babası çekmeceden ne çıkardı?', ['Bir mum', 'Bir kitap', 'Bir el feneri'], 2),
      Question('Ece duvarda hangi hayvanı yaptı?', ['Tavşan', 'Kuş', 'Köpek'], 0),
      Question('Ece sonunda neden karanlıkta kalmak istedi?', [
        'Uykusu geldiği için',
        'Oyunu sevdiği için',
        'Feneri bozulduğu için',
      ], 1),
    ],
  ),
  ReadingText(
    'ekmek-v1',
    1,
    'Fırında Bir Sabah',
    '''Deniz'in dedesi fırıncıydı. Deniz bir sabah onunla fırına gitti. Hava daha karanlıktı. Sokakta kimse yoktu ama fırının ışığı yanıyordu.

Dedesi önce un, su, tuz ve maya karıştırdı. Sonra hamuru yoğurdu. Üstünü temiz bir bezle örttü. "Şimdi bekleyeceğiz," dedi. Deniz beklemeyi pek sevmiyordu. Yine de sandalyeye oturdu.

Bir süre sonra dedesi bezi kaldırdı. Hamur iki katına çıkmıştı! Dedesi, "Bunu maya yaptı," diye anlattı. "Maya hamurun içine küçük hava kabarcıkları doldurur."

Ekmekler pişince her yer güzel koktu. Deniz ilk ekmeği komşuları Ayşe Teyze'ye götürdü. Ekmek hâlâ sıcacıktı.''',
    [
      Question('Dedesi hamurun üstünü neyle örttü?', ['Bezle', 'Tabakla', 'Kâğıtla'], 0),
      Question('Hamur neden büyüdü?', [
        'Deniz hamura daha çok su eklediği için',
        'Fırında piştiği için',
        'Maya içini havayla doldurduğu için',
      ], 2),
      Question('Deniz ilk ekmeği ne yaptı?', [
        'Evde sakladı',
        'Komşusuna götürdü',
        'Kuşlara verdi',
      ], 1),
    ],
  ),
  ReadingText(
    'golge-v1',
    1,
    'Gölgem Nerede?',
    '''Kerem sabah okula yürüyordu. Yerde uzun bir gölge gördü. Gölge, Kerem'den çok daha uzundu. Kerem kolunu kaldırdı, gölge de kolunu kaldırdı.

Öğle arasında bahçeye çıktı. Gölgesini aradı ve şaşırdı. Gölgesi küçücük olmuştu! Öğretmenine, "Gölgem neden kısaldı?" diye sordu.

Öğretmeni gökyüzünü gösterdi. "Sabah güneş alçaktaydı," dedi. "O zaman gölgeler uzun olur. Şimdi güneş yükseldi. Bu yüzden gölgeler kısaldı."

Kerem okuldan çıkarken yine yere baktı. Güneş alçalmıştı ve gölgesi yeniden uzamıştı. Sonra önünden bir bulut geçti. Gölge bir anda kayboldu. Kerem bulutun gitmesini bekledi ve gölgesine el salladı.''',
    [
      Question('Kerem\'in gölgesi ne zaman kısaydı?', ['Sabah', 'Öğle', 'Okul çıkışı'], 1),
      Question('Güneş alçakta olunca gölgeler nasıl olur?', ['Uzun', 'Kısa', 'Renkli'], 0),
      Question('Gölge sonunda neden kayboldu?', [
        'Kerem eve girdi',
        'Güneş battı',
        'Güneşin önüne bulut geldi',
      ], 2),
    ],
  ),
  ReadingText(
    'kopru-v1',
    1,
    'Derenin Üstündeki Köprü',
    '''Köyün yanından küçük bir dere akardı. Zeynep derenin bir yanında, Umut öbür yanında otururdu. İki arkadaş her gün birbirine el sallardı. Ama yan yana oynayamazlardı. Çünkü köprü çok uzaktaydı.

Bir gün fırtına çıktı ve büyük bir ağaç devrildi. Ağaç tam derenin üstüne düştü. Zeynep hemen ağaca çıkmak istedi. Annesi onu durdurdu. "Islak ağaç kayar," dedi. "Önce güvenli olmalı."

Köylüler toplandı. Ağacın üstünü düzelttiler. İki yanına sağlam birer korkuluk yaptılar. İki gün sonra yeni köprü hazırdı.

Köprüden ilk geçen Zeynep oldu. Umut onu ortada karşıladı. O günden sonra her gün birlikte oynadılar.''',
    [
      Question('Ağaç neden devrildi?', [
        'Köylüler kestiği için',
        'Fırtına çıktığı için',
        'Çok yaşlı olduğu için',
      ], 1),
      Question('Annesi Zeynep\'i neden durdurdu?', [
        'Okula geç kalmalarından korktuğu için',
        'Umut evde olmadığı için',
        'Islak ağaç kaygan olduğu için',
      ], 2),
      Question('Köylüler köprünün yanlarına ne yaptı?', ['Korkuluk', 'Çiçeklik', 'Bank'], 0),
    ],
  ),
  ReadingText(
    'kale-v1',
    1,
    'Kutudan Kale',
    '''Can'ların evine yeni bir buzdolabı geldi. Buzdolabının kutusu çok büyüktü. Babası kutuyu geri dönüşüme götürecekti. Can, "Önce ben kullanabilir miyim?" diye sordu. Babası kabul etti.

Can kutuyu odasının ortasına koydu. Babası kutuya bir kapı ve iki pencere kesti. Can duvarlara gri taşlar çizdi. Kardeşi Nil de en üste sarı bir bayrak yapıştırdı. Artık kocaman bir kaleleri vardı.

Bütün hafta kalede oynadılar. Bir gün kral, bir gün ejderha oldular. Sonunda kutu yıprandı ve yan yattı.

Can biraz üzüldü ama kutuyu babasıyla geri dönüşüme götürdü. Babası, "Bundan yeni bir kutu yapılacak," dedi. Can gülümsedi. "Belki o da kale olur," dedi.''',
    [
      Question('Kutunun içinden ne çıkmıştı?', ['Televizyon', 'Bisiklet', 'Buzdolabı'], 2),
      Question('Kaleye bayrağı kim yapıştırdı?', ['Nil', 'Can', 'Babası'], 0),
      Question('Kutu yıpranınca ne yaptılar?', [
        'Çöpe attılar',
        'Geri dönüşüme götürdüler',
        'Yeniden boyadılar',
      ], 1),
    ],
  ),
  ReadingText(
    'kayip-v1',
    1,
    'Kayıp Kitap',
    '''Defne kütüphaneden bir kitap almıştı. Kitabı yarın geri verecekti. Ama kitap ortada yoktu. Defne yatağının altına baktı. Dolabı da aradı. Kitabı bulamadı.

Ablası, "En son nerede okudun?" diye sordu. Defne gözlerini kapatıp düşündü. Dün önce mutfakta süt içmişti. Sonra balkona çıkmış ve orada okumuştu. Ardından telefon çalmış, içeri koşmuştu.

Defne hemen balkona gitti. Kitap orada da yoktu! Tam o sırada kedileri Boncuk'u gördü. Boncuk sepetinde uyuyordu. Başının altında mavi bir şey vardı.

Defne güldü. Kitabı Boncuk yastık yapmıştı! Kitabı yavaşça aldı ve yerine yumuşak bir bez koydu. Sonra kitabı hemen çantasına yerleştirdi.''',
    [
      Question('Ablası Defne\'ye nasıl yardım etti?', [
        'En son okuduğu yeri sordu',
        'Yeni bir kitap aldı',
        'Kütüphaneye gitti',
      ], 0),
      Question('Defne kitabı en son nerede okumuştu?', ['Mutfakta', 'Yatağında', 'Balkonda'], 2),
      Question('Defne sonunda kitabı neden çantasına koydu?', [
        'Ablasının kitabı görmemesi için',
        'Geri vermeyi unutmamak için',
        'Boncuk okusun diye',
      ], 1),
    ],
  ),

  // Seviye 2
  ReadingText(
    'ari-v1',
    2,
    'Arıların Dansı',
    '''Bir bal arısı zengin bir çiçek tarlası bulduğunda bu haberi kendine saklamaz. Kovana döner ve diğer arılara tarlanın yerini anlatır. Üstelik bunu konuşarak değil, dans ederek yapar.

Arı, peteğin üstünde düz bir çizgi boyunca ilerlerken karnını hızla iki yana sallar. Sonra bir yana dönüp başladığı yere gelir ve aynı çizgiyi yeniden yürür. Bu kez öbür yana döner. Yukarıdan bakılsa arının sekiz rakamına benzeyen bir yol çizdiği görülürdü.

Bu dansta iki önemli bilgi gizlidir. Düz çizginin yönü, tarlanın güneşe göre hangi tarafta olduğunu gösterir. Karın sallamanın süresi ise uzaklığı anlatır. Arı ne kadar uzun süre sallanırsa çiçekler o kadar uzaktadır.

Kovanın içi karanlıktır. Bu yüzden diğer arılar dansı gözleriyle izleyemez. Dansçıya iyice yaklaşır, antenleriyle ona dokunur ve titreşimlerini hissederler. Dansçının üzerindeki çiçek kokusu da onlara ne arayacaklarını söyler.

Bu davranışın anlamını Karl von Frisch adlı bilim insanı çözdü. Uzun yıllar arıları gözlemledi, bazılarını renkli noktalarla işaretledi ve yaptıkları dansları karşılaştırdı. Çalışmaları ona 1973 yılında Nobel Ödülü kazandırdı. Küçücük bir böceğin dansı, hayvanların birbirine ne kadar ayrıntılı bilgi verebildiğini göstermişti.''',
    [
      Question('Arı karnını uzun süre sallarsa bu ne anlama gelir?', [
        'Çiçekler uzaktadır',
        'Tehlike vardır',
        'Tarla çok küçüktür',
        'Kovan doludur',
      ], 0),
      Question('Diğer arılar dansı neden dokunarak izler?', [
        'Dansçı çok hızlı olduğu için',
        'Kokudan rahatsız oldukları için',
        'Arıların gözleri hiç görmediği için',
        'Kovanın içi karanlık olduğu için',
      ], 3),
      Question('Dansın düz çizgisi neyi gösterir?', [
        'Çiçeklerin rengini',
        'Arıların sayısını',
        'Tarlanın yönünü',
        'Havanın durumunu',
      ], 2),
      Question('Von Frisch bazı arıları neden işaretlemiş olabilir?', [
        'Onları öbür kovanların arılarından korumak için',
        'Hangi arının ne yaptığını izlemek için',
        'Daha hızlı uçmaları için',
        'Çiçeklerden korumak için',
      ], 1),
    ],
  ),
  ReadingText(
    'magara-v1',
    2,
    'Mağaradaki Ses',
    '''Okul gezisinin son durağı eski bir mağaraydı. Rehber, öğrencilere kask dağıttı ve gruptan ayrılmamalarını söyledi. İçerisi serin ve nemliydi. Tavandan sarkan taşların ucunda su damlaları parlıyordu.

Selin en arkada yürüyordu. Geniş bir salona girdiklerinde durup çantasını düzeltti. Başını kaldırdığında grubun ışıkları görünmüyordu. "Neredesiniz?" diye bağırdı. Karanlığın içinden bir ses aynı soruyu sordu: "Neredesiniz?"

Selin'in kalbi hızla çarpmaya başladı. Bir kez daha seslendi. Ses yine onun sözlerini tekrar etti. O anda fen dersini hatırladı. Ses, sert duvarlara çarpınca geri dönüyordu. Duyduğu şey bir yabancı değil, kendi sesinin yankısıydı.

Rahatlayınca daha iyi düşünebildi. Rehber gezinin başında, "Kaybolursanız olduğunuz yerde kalın," demişti. Selin yürümek yerine bir kayanın yanında durdu. Kaskındaki feneri geldiği yöne çevirdi ve ışığı düzenli aralıklarla açıp kapattı.

Birkaç dakika sonra uzaktan bir ışık ona aynı şekilde karşılık verdi. Rehber ve arkadaşı Arda geliyordu. Arda, Selin'in yokluğunu sayım sırasında fark etmişti. Rehber, "Yerinde kalman işimizi çok kolaylaştırdı," dedi.

Dönüş yolunda Arda, "Korktun mu?" diye sordu. Selin gülümsedi. "Evet," dedi. "Ama korktuğum şeyin kendi sesim olduğunu anlayınca geçti."''',
    [
      Question('Selin gruptan nasıl ayrı kaldı?', [
        'Başka bir yola saptı',
        'Çantasını düzeltmek için durdu',
        'Şaka yapmak için bir kayanın arkasına saklandı',
        'Arda\'yı aramaya gitti',
      ], 1),
      Question('Selin\'in duyduğu ses neydi?', [
        'Rehberin sesi',
        'Su damlalarının sesi',
        'Kendi sesinin yankısı',
        'Başka bir grubun sesi',
      ], 2),
      Question('Selin yerinde kalmaya neden karar verdi?', [
        'Rehberin sözünü hatırladığı için',
        'Feneri bozulduğu için',
        'Çok yorulduğu için',
        'Yolu kapalı gördüğü için',
      ], 0),
      Question('Hikâyeden hangi sonuç çıkarılabilir?', [
        'Mağaralar gezilmemelidir',
        'Yankı tehlikeli bir olaydır',
        'Yalnız yürüyen kişi gruptan daha hızlı ilerler',
        'Sakin düşünmek zor anda yardımcı olur',
      ], 3),
    ],
  ),
  ReadingText(
    'tuz-v1',
    2,
    'Sofradaki Tuzun Yolculuğu',
    '''Yemeğe serptiğimiz bir tutam tuz, sofraya gelene kadar uzun bir yol izler. Bu yol çoğu zaman denizde, bir gölde ya da yerin altında başlar.

Deniz suyu tuzludur. Çünkü yağmur ve akarsular, kayalardan çözdükleri mineralleri çok uzun zamandan beri denizlere taşır. Deniz suyu buharlaştığında mineraller geride kalır ve birikir.

İnsanlar bu olaydan yararlanır. Kıyılarda geniş ve sığ havuzlar yapılır, içlerine deniz suyu doldurulur. Güneş ve rüzgâr suyu yavaş yavaş buharlaştırır. Havuzun dibinde beyaz tuz kristalleri kalır. İşçiler ya da makineler bu tuzu toplar, yıkar ve kurutur.

Yerin altındaki tuz ise çok eski denizlerin izidir. Milyonlarca yıl önce kuruyan denizlerin tuzu, zamanla toprak ve kaya katmanlarının altında kalmıştır. Madenciler bu kaya tuzunu tüneller açarak çıkarır.

Buzdolabı yokken tuz bugünkünden çok daha değerliydi. İnsanlar eti, balığı ve peyniri tuzlayarak saklardı. Tuz, yiyeceğin içindeki suyu çektiği için onu bozan küçük canlıların çoğalması zorlaşırdı. Bu nedenle tuz uzak yerlere taşınır, ticareti yapılırdı.

Bugün tuz kolayca bulunuyor. Artık asıl sorun onu bulmak değil, fazla tüketmemek. Uzmanlar, çok tuzlu beslenmenin sağlığa zarar verebileceğini söylüyor.''',
    [
      Question('Deniz suyu buharlaşınca tuza ne olur?', [
        'Havaya karışır',
        'Geride kalır',
        'Tatlı suya dönüşür',
        'Yok olur',
      ], 1),
      Question('Yerin altındaki tuz nereden gelir?', [
        'Yağmur bulutlarından',
        'Yanardağlardan',
        'Madencilerin depolarından',
        'Kurumuş eski denizlerden',
      ], 3),
      Question('Tuz eskiden neden çok değerliydi?', [
        'Yiyecekleri saklamaya yaradığı için',
        'Yalnızca sarayların süslenmesinde kullanıldığı için',
        'Denizlerde bulunmadığı için',
        'Rengi beyaz olduğu için',
      ], 0),
      Question('Son paragrafta asıl vurgulanan nedir?', [
        'Tuzun bulunmasının zorlaştığı',
        'Tuz ticaretinin bittiği',
        'Tuzu ölçülü kullanmak gerektiği',
        'Tuzun artık hiçbir yemeğe konmaması gerektiği',
      ], 2),
    ],
  ),
  ReadingText(
    'fosil-v1',
    2,
    'Taşlaşan İzler',
    '''Milyonlarca yıl önce yaşamış bir hayvanı bugün kimse göremez. Yine de onun ne kadar büyük olduğunu, nasıl yürüdüğünü, hatta ne yediğini tahmin edebiliriz. Bunu fosillere borçluyuz.

Fosil, çok eski canlılardan günümüze kalan izlere denir. Bir kemik, bir kabuk, bir yaprak izi ya da çamurda kalmış bir ayak izi fosil olabilir.

Fosil oluşması için birkaç koşulun bir araya gelmesi gerekir. Örneğin ölen bir hayvanın kısa sürede çamur ya da kumla örtülmesi gerekir. Yoksa bedeni başka canlılar tarafından parçalanır veya çürür. Örtülen kemiklerin içine zamanla mineral taşıyan sular sızar. Mineraller kemiğin boşluklarını doldurur ve kemik taş gibi sertleşir. Üstteki katmanlar ise giderek kayaya dönüşür.

Fosiller, yağmur ve rüzgâr kayaları aşındırdığında yüzeye çıkabilir. Bilim insanları bir fosil bulduklarında hemen çekip almazlar. Önce yerini ölçer, fotoğrafını çekerler. Sonra çevresindeki toprağı küçük fırçalarla temizlerler. Çünkü fosilin hangi katmanda ve nasıl durduğu da önemli bir bilgidir.

Canlıların çok azı fosilleşir. Bu yüzden geçmişin resmi, parçalarının çoğu kayıp bir yapboza benzer. Her yeni fosil bu yapboza bir parça ekler ve bazen eski bir tahmini değiştirir.''',
    [
      Question('Aşağıdakilerden hangisi fosil olabilir?', [
        'Yeni kesilmiş bir dal',
        'Dün atılmış bir kabuk',
        'Çok eski bir ayak izi',
        'Deniz kıyısındaki kum',
      ], 2),
      Question('Ölen hayvanın hızla örtülmesi neden önemlidir?', [
        'Bedeni çürümeden korunur',
        'Rengi değişmez',
        'Yüzeye çabuk çıkar',
        'Daha hafif olur',
      ], 0),
      Question('Bilim insanları fosili neden hemen almaz?', [
        'Fosiller çok sıcak olduğu için',
        'Yağmuru bekledikleri için',
        'Kemiklerin kuruması gerektiği için',
        'Bulunduğu yer de bilgi verdiği için',
      ], 3),
      Question('Yazar geçmişi neden eksik bir yapboza benzetiyor?', [
        'Fosiller oyuncak yapıldığı için',
        'Canlıların çok azı fosilleştiği için',
        'Fosillerin renkleri birbirinden farklı olduğu için',
        'Bilim insanları boş zamanlarında oyun oynadığı için',
      ], 1),
    ],
  ),
  ReadingText(
    'nobet-v1',
    2,
    'Fenerdeki Gece',
    '''Nehir yaz tatilinde halasının yanına, küçük bir adaya gitmişti. Halası Sevgi, adadaki deniz fenerinin bakımından sorumluydu. Fenerin ışığı her akşam kendiliğinden yanar, sabah kendiliğinden sönerdi.

Bir gece şimşekler çakmaya başladı. Büyük bir gürültünün ardından evin ışıkları gitti. Nehir pencereye koştu. Fener de karanlıktı. Halası hemen yağmurluğunu giydi. "Yedek akü devreye girmemiş," dedi. "Balıkçılar henüz dönmedi. Işığı görmezlerse kayalıkları fark edemeyebilirler."

Birlikte yüz yirmi basamağı tırmandılar. Yukarıda halası bir dolap açtı ve kabloları incelemeye başladı. Nehir'e de el fenerini tutma görevini verdi. "Işığı elimden ayırma," dedi. Nehir'in kolu kısa sürede yoruldu. Yine de feneri kıpırdatmadı.

Halası gevşemiş bir kabloyu buldu ve yerine sıkıştırdı. Önce bir tık sesi duyuldu. Sonra büyük lamba yavaşça aydınlandı ve dönmeye başladı. Işık, karanlık denizin üstünden uzun bir kol gibi geçti.

Yarım saat sonra iki tekne limana girdi. Ertesi sabah balıkçılardan biri kapıyı çaldı ve bir kasa balık bıraktı. "Dün gece ışığı yakan ustaya," dedi. Sevgi Hala gülerek Nehir'i gösterdi. "Ustalar," diye düzeltti. "Dün gece iki kişiydik."''',
    [
      Question('Fener neden sönmüştü?', [
        'Elektrik kesilmiş, yedek akü çalışmamıştı',
        'Sabah olmuştu',
        'Balıkçılar limana dönünce onu elleriyle kapatmıştı',
        'Lambası kırılmıştı',
      ], 0),
      Question('Nehir\'in görevi neydi?', [
        'Kabloları sıkıştırmak',
        'Balıkçıları aramak',
        'El fenerini tutmak',
        'Basamakları saymak',
      ], 2),
      Question('Işığın hemen yanması neden önemliydi?', [
        'Evin ısınması için',
        'Teknelerin kayalıkları görebilmesi için',
        'Nehir\'in karanlıktan korkmadan uyuyabilmesi için',
        'Yağmurun dinmesi için',
      ], 1),
      Question('Sevgi Hala "Ustalar" diyerek ne anlatmak istedi?', [
        'Balıkçıların da usta olduğunu',
        'Fenerin bozulmadığını',
        'Balıkların az olduğunu',
        'Nehir\'in de katkısı olduğunu',
      ], 3),
    ],
  ),
  ReadingText(
    'damla-v1',
    2,
    'Bir Damlanın Yolculuğu',
    '''Bardağındaki su sana yeni görünebilir. Oysa Dünya'daki su çok eskidir ve sürekli yer değiştirir. Bugün içtiğin suyun bir bölümü, bir zamanlar bir buluttan düşmüş ya da bir buzulun içinde beklemiş olabilir.

Bu yolculuğu başlatan güç Güneş'tir. Güneş; denizleri, gölleri ve ıslak toprağı ısıtır. Isınan suyun bir bölümü buharlaşır ve havaya karışır. Su buharı gözle görülmez. Bitkiler de yapraklarından havaya su buharı verir.

Buhar yükseldikçe soğur. Yeterince soğuduğunda havadaki minik tozların çevresinde çok küçük su damlacıklarına dönüşür. Milyarlarca damlacık bir araya gelince bulut oluşur. Damlacıklar birleşip ağırlaştığında yağmur olarak düşer. Hava çok soğuksa kar da yağabilir.

Yere inen suyun hepsi aynı yolu izlemez. Bir bölümü derelere ve nehirlere akarak denize ulaşır. Bir bölümü toprağa sızar, kayaların arasında birikir ve yer altı suyunu oluşturur. Kuyulardan ve pınarlardan çıkan su buradan gelir. Bir bölümünü de bitkiler kökleriyle emer.

Bu dönüş hiç durmaz. Ancak kullanabileceğimiz tatlı su azdır. Dünya'daki suyun çok büyük bölümü tuzludur, tatlı suyun çoğu da buzullarda donmuştur. Bu nedenle suyu kirletmemek, onu az kullanmak kadar önemlidir.''',
    [
      Question('Su döngüsünü başlatan güç nedir?', [
        'Rüzgâr',
        'Nehirler',
        'Bitkiler',
        'Güneş\'in ısısı',
      ], 3),
      Question('Bulutlar nasıl oluşur?', [
        'Dumanın yükselmesiyle',
        'Buharın soğuyup damlacıklara dönüşmesiyle',
        'Deniz yüzeyinin donup havaya yükselmesiyle',
        'Yağmurun yere çarpmasıyla',
      ], 1),
      Question('Kuyulardan çıkan su nereden gelir?', [
        'Toprağa sızan sudan',
        'Doğrudan denizden',
        'Bulutların içinden',
        'Yapraklardan',
      ], 0),
      Question('Yazar neden suyu korumamızı istiyor?', [
        'Yağmurlar tamamen duracağı için',
        'Denizler kuruduğu için',
        'Kullanılabilir tatlı su az olduğu için',
        'Suyun tadı değiştiği için',
      ], 2),
    ],
  ),
  ReadingText(
    'bisiklet-v1',
    2,
    'Paslı Bisiklet',
    '''Emre her gün okuldan dönerken Hasan Usta'nın dükkânının önünden geçerdi. Dükkânın duvarına paslı, mavi bir bisiklet dayalıydı. Bir gün cesaretini toplayıp içeri girdi ve bisikletin fiyatını sordu.

Hasan Usta gözlüğünün üstünden baktı. "O satılık değil," dedi. "Zinciri kopuk, lastikleri patlak. Ama onarmak istersen senin olabilir. Aletler benden, emek senden."

Emre, hafta sonları dükkâna gelmeye başladı. İlk gün yalnızca pas temizledi. Elleri kapkara oldu ama bisiklet pek değişmedi. İkinci hafta lastiği yamamaya çalıştı. Yamayı aceleyle yapıştırdığı için lastik yine hava kaçırdı. Emre sinirlenip aleti yere bıraktı.

Hasan Usta kızmadı. Lastiği bir kova suya batırdı. Küçük hava kabarcıkları deliğin yerini gösteriyordu. "Önce dinle, sonra onar," dedi. "Her arıza sana bir şey söyler." Emre bu kez yüzeyi iyice kuruladı, yamayı bastırdı ve bekledi. Lastik sağlam kaldı.

Altı hafta sonra bisiklet hazırdı. Boyası hâlâ yer yer çizikti. Usta, "İstersen yeniden boyayabiliriz," dedi. Emre parmağını bir çiziğin üstünde gezdirdi ve başını salladı. "Böyle kalsın," dedi. "Her çiziğin hikâyesini biliyorum."

Ertesi cumartesi Emre yine dükkâna geldi. Yanında, zinciri kopmuş bir bisikletle sınıf arkadaşı vardı.''',
    [
      Question('Hasan Usta bisikleti hangi koşulla verdi?', [
        'Emre parasını ödeyince',
        'Emre onu onarınca',
        'Emre okulu bitirince',
        'Emre dükkânı temizleyince',
      ], 1),
      Question('İlk yama neden tutmadı?', [
        'Yama küçüktü',
        'Lastik yeniydi',
        'Usta yardım etmedi',
        'Emre acele etmişti',
      ], 3),
      Question('Usta deliğin yerini nasıl buldu?', [
        'Lastiği suya batırarak',
        'Büyüteçle bakarak',
        'Lastiği keserek',
        'Emre\'ye sorarak',
      ], 0),
      Question('Son paragraf bize ne düşündürüyor?', [
        'Emre bisikletten sıkıldı',
        'Dükkân kapanacak',
        'Emre öğrendiğini paylaşacak',
        'Arkadaşı bisikletini satacak',
      ], 2),
    ],
  ),
  ReadingText(
    'ahtapot-v1',
    2,
    'Sekiz Kollu Bilmece',
    '''Denizlerin en ilginç canlılarından biri ahtapottur. Üç kalbi vardır, kanı mavidir ve bedeninde tek bir kemik bile bulunmaz. Bu özelliklerin her biri onun yaşamını kolaylaştırır.

Kemiksiz olması, ahtapota şaşırtıcı bir esneklik verir. Bedenindeki en sert bölüm, papağan gagasına benzeyen ağzıdır. Gagasının geçebildiği hemen her delikten bütün bedenini geçirebilir. Böylece kaya aralıklarına saklanır ve kendisinden büyük avcılardan kurtulur.

Ahtapot görünüşünü de değiştirebilir. Derisinde renk taşıyan çok sayıda küçük kesecik vardır. Bunları açıp kapatarak saniyeler içinde kumun ya da kayanın rengini alabilir. Derisini pürüzlü hâle getirip yosuna da benzeyebilir. Saklanmak yetmezse suya koyu bir mürekkep bırakır ve bulanıklığın içinden hızla uzaklaşır.

Kolları da çok özeldir. Sinir hücrelerinin büyük bölümü beyninde değil, kollarındadır. Kollarındaki vantuzlar yalnızca tutmaya yaramaz, dokunduğu şeyin tadını da algılar. Yani ahtapot, bir taşın altını yoklarken aynı zamanda orada yenebilecek bir şey olup olmadığını anlar.

Araştırmalarda ahtapotların kavanoz kapağı açabildiği ve basit sorunları çözebildiği görülmüştür. Buna karşın çoğu türün ömrü kısadır, birkaç yılı geçmez. Bilim insanları, bu kadar kısa yaşayan bir canlının nasıl bu kadar becerikli olabildiğini hâlâ araştırıyor.''',
    [
      Question('Ahtapot dar deliklerden nasıl geçebilir?', [
        'Kollarını bırakarak',
        'Suyu iterek',
        'Kemiği olmadığı için',
        'Rengini değiştirerek',
      ], 2),
      Question('Ahtapot mürekkebi ne zaman kullanır?', [
        'Kaçmak istediğinde',
        'Yemek yerken',
        'Uyurken',
        'Yuva yaparken',
      ], 0),
      Question('Vantuzların tutmak dışında ne işi vardır?', [
        'Ses çıkarmak',
        'Suyu temizlemek',
        'Işık vermek',
        'Tat almak',
      ], 3),
      Question('Bilim insanlarını şaşırtan nedir?', [
        'Üç kalbinin olması',
        'Kısa ömrüne karşın becerikli olması',
        'Denizde yaşaması',
        'Kendisinden büyük avcılardan saklanabilmesi',
      ], 1),
    ],
  ),

  // Seviye 3
  ReadingText(
    'gorev-v1',
    3,
    'Aynı Anda İki İş',
    '''Ders çalışırken mesajlara bakmak, toplantıda e-posta yanıtlamak ya da yemek yerken haberleri taramak... Birçok kişi bu alışkanlığı bir beceri sayar ve "çoklu görev" diye adlandırır. Oysa dikkat gerektiren iki işte beynimiz çoğu zaman ikisini birden yürütmez. Aralarında hızla gidip gelir.

Her geçişin küçük bir bedeli vardır. Zihin, bıraktığı işin kurallarını bir kenara koymak ve yeni işin kurallarını öne çağırmak zorundadır. Bu süre tek başına çok kısadır. Ancak gün içinde yüzlerce kez tekrarlandığında hem zaman kaybettirir hem de hata olasılığını artırır. Üstelik bir önceki iş zihinden hemen silinmez. Yarım kalan bir konuşma, yeni açılan sayfayı okurken de dikkatimizin bir köşesini meşgul eder.

Elbette her ikili uğraş sorun yaratmaz. Yürürken sohbet edebiliriz, çünkü yürümek çoğumuz için otomatikleşmiştir. Sorun, iki işin de aynı zihinsel kaynağa ihtiyaç duymasıyla başlar. Bir metni okurken başka bir konuşmayı izlemek bu yüzden zordur: İkisi de dili işlememizi gerektirir.

İlginç olan, kendimizi bu konuda iyi değerlendiremememizdir. Bazı araştırmalarda, çoklu görevde kendine en çok güvenen kişilerin testlerde özellikle başarılı olmadığı görülmüştür. Hızlı geçişler insana üretken olduğu duygusunu verir, ama bu duygu yapılan işin niteliğini göstermez.

Çözüm, dikkati demir bir iradeyle zorlamak değildir. Çevreyi düzenlemek çoğu zaman daha etkilidir. Telefonu başka bir odaya bırakmak, bildirimleri belirli saatlerde toplu okumak ve bir işi bitirmeden ötekini açmamak geçiş sayısını azaltır. Çalışma süresini kısa tutup ardından gerçek bir mola vermek de işe yarayabilir.

Tek işe odaklanmak ilk başta yavaş görünür. Fakat gün sonunda ölçüt, kaç işe dokunduğumuz değil, kaçını gerçekten tamamladığımızdır.''',
    [
      Question('Yazara göre dikkat gerektiren iki işte beyin genellikle ne yapar?', [
        'İkisini eşit dikkatle birlikte yürütür',
        'İşler arasında hızla geçiş yapar',
        'Zor olanı tamamen bırakır',
        'İki katı hızlı çalışır',
      ], 1),
      Question('Yürürken sohbet edebilmemiz neyle açıklanıyor?', [
        'Sohbet etmenin hiçbir dikkat gerektirmemesiyle',
        'Yürümenin dili kullanmasıyla',
        'Açık havanın etkisiyle',
        'Yürümenin otomatikleşmiş olmasıyla',
      ], 3),
      Question('Yazar dikkat için öncelikle neyi öneriyor?', [
        'Çevreyi düzenlemeyi',
        'İradeyi zorlamayı',
        'Molaları kaldırmayı',
        'Daha çok iş seçmeyi',
      ], 0),
      Question('Üretken hissetmekle ilgili hangi sonuca varılabilir?', [
        'Her zaman doğru bir ölçüdür',
        'Yalnızca işinde uzman olan kişilerde görülür',
        'Gerçek verimi göstermeyebilir',
        'Hata yapılmasını önler',
      ], 2),
    ],
  ),
  ReadingText(
    'kahve-v1',
    3,
    'Bir Fincanın Haritası',
    '''Kahvenin başlangıcı, gerçekle masalın iç içe geçtiği bir hikâyedir. En bilinen anlatıya göre Etiyopyalı bir çoban, keçilerinin kırmızı meyveler yedikten sonra canlandığını fark eder. Bu öykü olaylardan yüzyıllar sonra yazıya geçtiği için tarihçiler ona temkinli yaklaşır. Daha güvenilir izler bizi 15. yüzyılda Yemen'e götürür. Burada kahvenin, gece ibadetlerinde uyanık kalmak isteyen dervişler arasında içildiği biliniyor.

İçecek, ticaret ve hac yollarını izleyerek Mekke'ye, Kahire'ye ve 16. yüzyılda İstanbul'a ulaştı. Şehirde açılan kahvehaneler kısa sürede yalnızca bir şey içilen yerler olmaktan çıktı. İnsanlar buralarda satranç oynuyor, şiir dinliyor, haberleri konuşuyordu. Farklı mesleklerden kişilerin aynı odada oturup sohbet etmesi yeni bir toplumsal alan yaratmıştı.

Bu durum herkesi memnun etmedi. Yöneticiler, denetleyemedikleri konuşmalardan kaygı duydu ve kahvehaneler zaman zaman yasaklandı. Yasakların sık sık yinelenmesi, aslında pek de başarılı olmadıklarını düşündürür.

Kahve 17. yüzyılda Avrupa'ya yayıldığında benzer bir süreç yaşandı. Londra'daki bazı kahvehanelerde bir fincan parasına gazete okunabiliyor, saatlerce tartışma dinlenebiliyordu. Denizcilerin ve tüccarların buluştuğu bir kahvehane, zamanla dünyanın tanınmış sigorta piyasalarından birinin doğduğu yer oldu.

Hikâyenin karanlık bir yüzü de var. Talep arttıkça Avrupalı devletler, sömürgelerinde geniş kahve tarlaları kurdu. Bu tarlalarda çoğu zaman köleleştirilmiş ya da zorla çalıştırılan insanların emeği kullanıldı. Fincandaki keyif, uzaktaki ağır bir bedelin üstünde yükseliyordu.

Bugün kahve milyonlarca çiftçinin geçim kaynağıdır. Ancak fiyatlar hızla değişebildiği için küçük üreticiler kazançlarını önceden kestiremez. İklimin ısınması da uygun tarım alanlarını tehdit ediyor. Bir fincan kahve bu yüzden yalnızca bir içecek değil; ticaretin, sohbetin ve eşitsizliğin birlikte çizdiği bir haritadır.''',
    [
      Question('Tarihçiler çoban öyküsüne neden temkinli yaklaşıyor?', [
        'Keçilerin kırmızı meyve yemediği kanıtlandığı için',
        'Öykü çok sonra yazıya geçtiği için',
        'Öykü İstanbul\'da geçtiği için',
        'Kahve Avrupa\'da bulunduğu için',
      ], 1),
      Question('Yöneticileri kahvehanelerde asıl ne kaygılandırdı?', [
        'Denetleyemedikleri konuşmalar',
        'Kahvenin halk için fazla pahalı olması',
        'Satranç oynanması',
        'Dükkânların küçüklüğü',
      ], 0),
      Question('Yasakların sık yinelenmesinden ne çıkarılıyor?', [
        'Halkın kahveyi sevmediği',
        'Kahvenin tükendiği',
        'Yasakların pek işe yaramadığı',
        'Kahvehanelerin yalnızca Yemen\'de açıldığı',
      ], 2),
      Question('Yazar kahveyi neden bir haritaya benzetiyor?', [
        'Fincanlarda harita olduğu için',
        'Kahve yalnızca denizciler tarafından içildiği için',
        'Çekirdeklerinin biçimi bazı ülkelerin sınırlarına benzediği için',
        'Ticareti, sohbeti ve eşitsizliği birlikte gösterdiği için',
      ], 3),
    ],
  ),
  ReadingText(
    'unutma-v1',
    3,
    'Unutmanın Eğrisi',
    '''Alman psikolog Hermann Ebbinghaus, 1880'lerde belleği ölçmek için alışılmadık bir yol seçti: Kendi üzerinde deney yaptı. Önceden bildiği sözcüklerin sonucu etkilemesini istemediği için anlamsız heceler uydurdu. Bu hecelerden oluşan listeleri ezberledi, ardından belirli aralıklarla ne kadarını hatırladığını sınadı.

Elde ettiği sonuç bugün "unutma eğrisi" adıyla anılıyor. Öğrendiklerimizin önemli bir bölümünü ilk saatlerde ve günlerde yitiriyoruz. Sonra kayıp yavaşlıyor. Yani unutma düz bir yokuş değil, başta dik inen ve giderek yataylaşan bir eğridir. Eğrinin ne kadar dik olacağı malzemeye göre değişir. Anlamlı bir metin, rastgele hecelerden genellikle çok daha iyi hatırlanır.

Bu bulgunun umut verici bir yanı da var. Bir bilgiyi unutmaya başladığımız sırada tekrar edersek bellek güçlenir ve sonraki unutma yavaşlar. Araştırmacılar buna aralıklı tekrar diyor. Aynı konuyu bir gecede dört saat çalışmak yerine dört ayrı güne bölmek, toplam süre değişmese bile çoğu zaman daha kalıcı sonuç verir.

Tekrarın biçimi de önemlidir. Notları yeniden okumak insana konuyu biliyormuş duygusu verir. Çünkü satırlar tanıdık gelir. Ancak tanımak ile hatırlamak aynı şey değildir. Defteri kapatıp bilgiyi kendi sözlerimizle anlatmaya çalışmak daha zordur, fakat öğrenmeyi daha çok destekler. Hatırlarken yaşanan o küçük zorlanma, çalışmanın boşa gittiğini değil, işe yaradığını gösterebilir.

Unutmayı bütünüyle bir kusur saymak da doğru olmaz. Dün sabah gördüğümüz her yüzü, her tabelayı saklasaydık gerekli olanı bulmak zorlaşırdı. Bellek bir depo gibi her şeyi yığmaz; kullanılanı öne çıkarır, kullanılmayanı geri çeker.

O hâlde asıl soru "Nasıl hiç unutmam?" değil, "Neyi, ne zaman yeniden hatırlamalıyım?" olmalıdır. Ebbinghaus'un uydurma heceleri, öğrenmenin tek seferlik bir olay değil, aralıklarla sürdürülen bir alışkanlık olduğunu göstermeye devam ediyor.''',
    [
      Question('Ebbinghaus neden anlamsız heceler kullandı?', [
        'Ezberlemesi kolay olduğu için',
        'Başka sözcük bulamadığı için',
        'Önceki bilgilerin sonucu etkilememesi için',
        'Öğrencilerine yeni bir dil öğretmek istediği için',
      ], 2),
      Question('Unutma eğrisi nasıl bir değişim gösterir?', [
        'Başta hızlı, sonra yavaş',
        'Başta yavaş, sonra hızlı',
        'Her gün aynı miktarda',
        'Yalnızca yaşlılıkta belirgin',
      ], 0),
      Question('Notları yeniden okumak neden yanıltıcı olabilir?', [
        'Ders notları çoğunlukla yanlış bilgi içerdiği için',
        'Çok uzun sürdüğü için',
        'Gözleri yorduğu için',
        'Tanıdık gelmek hatırlamak sanıldığı için',
      ], 3),
      Question('Yazarın unutmaya bakışı nedir?', [
        'Tedavi edilmesi gereken ciddi bir hastalıktır',
        'Gereksizi geri çekerek yarar da sağlar',
        'Öğrenmeyi olanaksız kılar',
        'Yalnızca tembellikten kaynaklanır',
      ], 1),
    ],
  ),
  ReadingText(
    'projeksiyon-v1',
    3,
    'Haritalar Neden Yanıltır?',
    '''Bir portakalın kabuğunu tek parça soyup masaya düzgünce yaymayı deneyin. Kabuk ya yırtılır ya da buruşur. Harita yapanlar da aynı sorunla karşı karşıyadır: Küreye benzeyen bir yüzeyi, bozmadan düz bir kâğıda aktarmak olanaksızdır. Bu yüzden her dünya haritası bir şeyden vazgeçer. Kimi alanları, kimi biçimleri, kimi de uzaklıkları bozar.

En tanınmış örnek, Gerardus Mercator'un 1569'da yayımladığı haritadır. Mercator, denizcilere yardım etmek istiyordu. Haritasında yönler öyle korunuyordu ki pusulayla sabit bir yönde ilerleyen geminin yolu düz bir çizgi olarak çizilebiliyordu. Bu, açık denizde büyük kolaylıktı.

Ancak bu kolaylığın bir bedeli vardı. Ekvator'dan uzaklaştıkça kara parçaları olduğundan büyük görünür. Haritada Grönland ile Afrika birbirine yakın büyüklükte durur. Gerçekte Afrika, Grönland'ın yaklaşık on dört katıdır. Harita hatalı çizilmiş değildir; yalnızca alanları karşılaştırmak için tasarlanmamıştır.

Sorun, aracın amacı dışında kullanılmasıyla başladı. Denizciler için yapılan harita uzun yıllar okul duvarlarını süsledi. Nesiller boyunca öğrenciler, kutuplara yakın ülkeleri gerçekte olduğundan çok daha büyük sandı. Bazı araştırmacılar, bu görüntünün ülkelerin önemine ilişkin düşüncelerimizi de etkileyebileceğini savundu.

Alanları doğru oranda gösteren haritalar da vardır. Fakat onlarda kıtaların biçimi gerilmiş ya da basılmış görünür. Günümüzde birçok atlas, hiçbir özelliği tam korumayan ama bütün bozulmaları makul düzeyde tutan haritalar kullanır.

Kusursuz harita yoksa yapılacak şey haritalara güvenmemek değildir. Önce ne için yapıldıklarını sormaktır. Aynı soru grafikler, sıralamalar ve istatistikler için de geçerlidir. Her biri dünyayı sadeleştirir. Sadeleştirirken neyi koruduğunu ve neyi gözden çıkardığını bilmek, gördüğümüzü doğru okumanın ilk koşuludur.''',
    [
      Question('Portakal kabuğu örneği neyi açıklıyor?', [
        'Haritaların basımında neden özel kâğıt kullanıldığını',
        'Dünyanın rengini',
        'Küresel yüzeyin bozulmadan düzleştirilemeyeceğini',
        'Denizcilerin ne yediğini',
      ], 2),
      Question('Mercator haritası denizcilere neden yararlıydı?', [
        'Sabit yönlü rotalar düz çizgi olduğu için',
        'Alanları doğru gösterdiği için',
        'Küçük ve hafif olduğu için',
        'Bütün limanların adlarını ve derinliklerini içerdiği için',
      ], 0),
      Question('Yazara göre sorun nereden doğdu?', [
        'Mercator\'un ölçüm hatasından',
        'Haritanın amacı dışında kullanılmasından',
        'Afrika\'nın haritada hiç gösterilmemesinden',
        'Atlasların yasaklanmasından',
      ], 1),
      Question('Metnin ana düşüncesi nedir?', [
        'Haritalara güvenilmemelidir',
        'En iyi harita Mercator\'unkidir',
        'Okullarda düz haritalar yasaklanıp yalnızca küre kullanılmalıdır',
        'Bir aracın neyi koruyup neyi bozduğu bilinmelidir',
      ], 3),
    ],
  ),
  ReadingText(
    'direnc-v1',
    3,
    'Görünmeyen Yarış',
    '''Alexander Fleming 1928'de laboratuvarına döndüğünde, bakteri yetiştirdiği kaplardan birine küf bulaştığını gördü. Küfün çevresindeki bakteriler yok olmuştu. Bu gözlem penisilinin yolunu açtı. Maddenin geniş ölçüde kullanılabilir bir ilaca dönüşmesi ise başka bilim insanlarının yıllar süren çalışmasını gerektirdi. Sonuçta bir zamanlar ölümcül olabilen pek çok enfeksiyon tedavi edilebilir hâle geldi.

Fleming bir tehlikeyi de erkenden dile getirdi: İlaç yanlış kullanılırsa bakteriler ona dayanıklı hâle gelebilirdi. Bugün "antibiyotik direnci" dediğimiz sorun tam olarak budur.

Direnç, bakterilerin ilacı tanıyıp bilinçli olarak önlem almasıyla oluşmaz. Büyük bir bakteri topluluğunda rastlantısal farklılıklar bulunur. Bazıları ilaçtan daha az etkilenir. Antibiyotik duyarlı bakterileri öldürdüğünde geriye dayanıklı olanlar kalır ve çoğalır. Üstelik bakteriler direnç sağlayan genleri birbirine aktarabilir. Antibiyotiği ne kadar sık ve gereksiz kullanırsak bu seçilimi o kadar hızlandırırız.

Yaygın yanlışlardan biri, antibiyotiğin her hastalığa iyi geldiği inancıdır. Antibiyotikler bakterilere karşı etkilidir. Soğuk algınlığı ve grip gibi hastalıklara ise virüsler yol açar; antibiyotikler virüslere etki etmez. Bir başka yanlış, evde kalan ilacı benzer bir şikâyette kullanmaktır. Hangi ilacın ne kadar süreyle kullanılacağına hekim karar vermelidir.

Sorun yalnızca hastanelerle sınırlı değildir. Antibiyotikler hayvancılıkta da kullanılır ve dirençli bakteriler insanlar, hayvanlar ve çevre arasında yayılabilir. Yeni bir antibiyotik geliştirmek uzun ve pahalıdır. Bu nedenle eldeki ilaçların etkisini korumak, yenilerini bulmak kadar değerlidir.

El yıkamak, aşıları ihmal etmemek ve ilaçları yalnızca gerektiğinde kullanmak sıradan önlemler gibi görünebilir. Oysa önlenen her enfeksiyon, kullanılmayan bir antibiyotik demektir. Bu yarışta amaç bakterileri bütünüyle yenmek değil, onlara gereksiz yere avantaj vermemektir.''',
    [
      Question('Fleming hangi tehlikeye dikkat çekmişti?', [
        'Küfün bütün laboratuvarlara yayılıp hastalık yapmasına',
        'İlacın çok pahalı olmasına',
        'Virüslerin çoğalmasına',
        'Yanlış kullanımın dayanıklı bakteriler doğurmasına',
      ], 3),
      Question('Metne göre direnç nasıl yaygınlaşır?', [
        'Duyarlılar ölür, dayanıklılar çoğalır',
        'Bakteriler ilacı tanıyıp bilinçli önlem alır',
        'Virüsler bakteriye dönüşür',
        'İlaç bakterileri besler',
      ], 0),
      Question('Grip için antibiyotik neden uygun değildir?', [
        'Grip kendiliğinden hiç geçmediği için',
        'İlaç artık yalnızca hayvancılıkta kullanıldığı için',
        'Gribe virüsler yol açtığı için',
        'Grip küften bulaştığı için',
      ], 2),
      Question(
        '"Önlenen her enfeksiyon, kullanılmayan bir antibiyotik demektir" sözü neyi anlatır?',
        [
          'İlaçların tamamen bırakılması gerektiğini',
          'Korunmanın direnci de yavaşlatacağını',
          'Aşıların içinde az miktarda antibiyotik bulunduğunu',
          'Hastanelerin gereksiz olduğunu',
        ],
        1,
      ),
    ],
  ),
  ReadingText(
    'derin-v1',
    3,
    'Güneşsiz Yaşam',
    '''Uzun süre boyunca yaşamın temelinde her zaman Güneş olduğu düşünülürdü. Bitkiler ışıkla besin üretir, otçullar bitkileri, etçiller otçulları yer. Derin denizin dibine ise ışık ulaşmaz. Bu nedenle orada yalnızca yukarıdan düşen artıklarla beslenen, seyrek bir yaşam bekleniyordu.

1977'de Galápagos Adaları yakınlarında dalan araştırmacılar bu beklentiyi değiştiren bir görüntüyle karşılaştı. Yaklaşık iki buçuk kilometre derinlikte, deniz tabanındaki çatlaklardan sıcak su fışkırıyordu. Bacaların çevresi çıplak değildi. Dev tüp solucanları, midyeler ve yengeçler kalabalık topluluklar oluşturmuştu. Ekibin asıl amacı jeolojik bir olayı incelemekti; gemide biyolog bile yoktu.

Peki bu canlılar neyle besleniyordu? Yanıt bakterilerdeydi. Bacalardan çıkan su, hidrojen sülfür gibi kimyasal maddeler taşır. Bazı bakteriler bu maddelerden elde ettikleri enerjiyle besin üretir. Bu olaya kemosentez denir. Yani burada besin zincirinin ilk halkasında ışığı kullanan bitkiler değil, kimyasal enerjiyi kullanan mikroplar vardır.

Dev tüp solucanının ağzı ve midesi yoktur. Bedeninin içinde milyarlarca bakteri barındırır. Solucan onlara gerekli maddeleri taşır, bakteriler de ona besin sağlar. İki taraf da bu ortaklıktan kazançlı çıkar.

Bu topluluklar kalıcı değildir. Yer kabuğundaki hareketler bir bacayı susturabilir, birkaç kilometre ötede yenisini açabilir. Baca sönünce çevresindeki yaşam da dağılır. Canlıların yeni bacalara nasıl ulaştığı hâlâ araştırılan sorular arasındadır. Larvalarının akıntılarla taşındığı düşünülüyor.

Keşfin etkisi denizle sınırlı kalmadı. Yaşam ışık olmadan da sürebiliyorsa onu ararken yalnızca güneşli yüzeylere bakmak yeterli olmayabilir. Jüpiter'in ve Satürn'ün bazı uydularında, buz kabuğunun altında okyanuslar bulunduğuna ilişkin güçlü işaretler var. Orada yaşam olduğu bilinmiyor. Fakat deniz dibindeki karanlık bacalar, bu sorunun neden ciddiye alındığını açıklıyor.''',
    [
      Question('1977\'deki dalışın asıl amacı neydi?', [
        'Yeni canlı türleri bulmak',
        'Jeolojik bir olayı incelemek',
        'Batık bir gemiyi aramak',
        'Balıkçılık yapmak',
      ], 1),
      Question('Baca çevresinde besin zincirini başlatan nedir?', [
        'Yüzeyden dibe kadar ulaşan güneş ışığı',
        'Deniz yosunları',
        'Kimyasal enerji kullanan bakteriler',
        'Dev yengeçler',
      ], 2),
      Question('Tüp solucanı ile bakteriler arasındaki ilişki nasıldır?', [
        'İki tarafa da yarar sağlar',
        'Solucana zarar verir',
        'Bakterileri yok eder',
        'Rastlantısal ve önemsizdir',
      ], 0),
      Question('Keşif, uzayda yaşam arayışını nasıl etkiledi?', [
        'Uydularda yaşamı kanıtladı',
        'Uydulara araç gönderilmesini tamamen durdurdu',
        'Yalnızca Mars\'ı öne çıkardı',
        'Işıksız ortamların da düşünülmesini sağladı',
      ], 3),
    ],
  ),
  ReadingText(
    'tren-v1',
    3,
    'Son Tren',
    '''İstasyonun saati on biri kırk geçeyi gösteriyordu. Ayla bilet gişesinin kapalı olduğunu görünce adımlarını hızlandırdı. Peronda yalnızca bir kişi vardı: Dizlerinin üstünde eski bir keman kutusu tutan yaşlı bir adam.

"Son tren geçti mi?" diye sordu Ayla, nefes nefese.

"Daha değil," dedi adam. "Ama gecikecek. Hep gecikir."

Ayla bankın öbür ucuna oturdu ve telefonunu çıkardı. Ertesi sabah başka bir şehirde iş görüşmesi vardı. Hazırladığı yanıtları dördüncü kez okumaya başladı. Dudakları kıpırdıyor, ayağı durmadan yere vuruyordu. Adam bir süre onu izledi.

"Sınav mı?" diye sordu.

"Onun gibi bir şey. İş görüşmesi. Bir yanlış yaparsam her şey biter."

Adam güldü ama alaycı değildi. Keman kutusunu açtı. İçindeki çalgının gövdesinde, bir uçtan öbürüne uzanan ince bir çatlak vardı. "İlk büyük konserimden bir saat önce düşürdüm," dedi. "Ben de her şey bitti sanmıştım. Yedek kemanım yoktu. Çatlağı bantladım ve sahneye çıktım."

"Nasıl geçti?"

"Kötü başladı. Ses boğuktu, ellerim titriyordu. Sonra bir şey fark ettim: Kimse kusursuz bir keman dinlemeye gelmemişti. Müzik dinlemeye gelmişlerdi." Kutuyu yavaşça kapattı. "O kemanı onarttım ama çatlağın izini bıraktırdım."

Uzaktan rayların uğultusu duyuldu. Trenin ışığı perona vurduğunda Ayla telefonuna baktı. Ezberlediği cümleler ekranda düzgün sıralar hâlinde duruyordu. Bir an düşündü, sonra ekranı kapatıp telefonu çantasına koydu.

Kapılar açıldı. Ayla içeri girdi, dönüp adama baktı. Yaşlı adam yerinden kalkmamıştı.

"Siz binmiyor musunuz?"

"Ben kimseyi beklemiyorum, bir yere de gitmiyorum," dedi adam. "Evim şu köşede. Geceleri istasyonu severim. Burada herkes bir şeyin başındadır."

Tren hareket etti. Ayla pencereden, sarı ışığın altında küçülen figürü izledi. Sabahki görüşmeyi düşündü. Yine heyecanlıydı. Ama ayağı artık yere vurmuyordu.''',
    [
      Question('Ayla neden yolculuk yapıyordu?', [
        'Bir konsere katılmak için',
        'Ailesini görmek için',
        'Keman almak için',
        'Bir iş görüşmesi için',
      ], 3),
      Question('Adam kemandaki çatlağın izini neden bıraktırmış olabilir?', [
        'Onarım parası yetmediği için',
        'O gün öğrendiğini hatırlamak için',
        'Kemanı bir müzeye satmak istediği için',
        'Çatlak sesi güzelleştirdiği için',
      ], 1),
      Question('Ayla\'nın telefonunu kapatması neyi gösterir?', [
        'Görüşmeye gitmekten vazgeçtiğini',
        'Pilinin bittiğini',
        'Kusursuz olma baskısını bıraktığını',
        'Adamın sözlerine kızıp konuşmayı bitirdiğini',
      ], 2),
      Question('Son cümle Ayla hakkında ne anlatıyor?', [
        'Heyecanı sürse de sakinleştiğini',
        'Trende uyuduğunu',
        'Görüşmenin sonucunu önceden öğrendiğini',
        'Ayağının incindiğini',
      ], 0),
    ],
  ),
  ReadingText(
    'oneri-v1',
    3,
    'Sırada Ne Var?',
    '''Bir video bitiyor, hemen ardından yenisi başlıyor. Bir şarkı dinliyorsunuz, uygulama "Bunu da sevebilirsin" diyor. Bu önerileri çoğunlukla bir insan seçmez. Arkalarında, davranışlarımızdan örüntü çıkaran öneri sistemleri vardır.

Temel düşüncelerden biri oldukça basittir. Sizinle benzer seçimler yapan kişilerin beğendiği, ama sizin henüz görmediğiniz bir içerik, büyük olasılıkla ilginizi çeker. Sistem bir filmin neden güzel olduğunu bilmek zorunda değildir. Yalnızca hangi seçimlerin birlikte ortaya çıktığına bakması yetebilir. Başka yöntemler ise içeriğin türü, süresi ya da konusu gibi özelliklerini karşılaştırır.

Burada gözden kaçan bir soru vardır: Sistem neyi başarı sayıyor? Ölçüt izleme süresiyse ekranda daha uzun tutan içerikler öne çıkar. Oysa uzun süre izlediğimiz her şeyden memnun kalmayız. Gece yarısı bitirdiğimiz bir dizi, sabah pişmanlık yaratabilir. Sistem tıklamayı ve süreyi kolayca ölçer; pişmanlığı ölçmesi ise çok daha zordur.

İkinci mesele döngüdür. Öneriler seçimlerimizi, seçimlerimiz de sonraki önerileri biçimlendirir. Birkaç kez aynı türe tıklayan kişi, giderek daha çok o türle karşılaşabilir. Bu durumun insanları ne ölçüde dar bir çevreye kapattığı araştırmacılar arasında tartışmalıdır. Etkinin kişiye ve platforma göre değiştiğini gösteren çalışmalar var. Yine de karşımıza çıkan listenin dünyanın tamamı olmadığını unutmamak gerekir.

Öneri sistemleri bütünüyle zararlı değildir. Milyonlarca kitap arasında elle arama yapmak olanaksızdır ve iyi bir öneri, hiç duymadığımız bir yazarı tanıtabilir. Mesele, direksiyonun kimde olduğudur.

Bunu korumanın küçük yolları vardır. Otomatik oynatmayı kapatmak, her bölümün sonunda yeniden karar vermeyi sağlar. Uygulamayı açmadan önce ne aradığını bilmek, akışa kapılmayı zorlaştırır. Arada bir arkadaşa ya da kütüphaneciye danışmak ise hiçbir sistemin tahmin etmediği kapıları açabilir. "Sırada ne var?" sorusunun yanıtını bazen kendimiz vermeliyiz.''',
    [
      Question('Metne göre öneri sistemi bir filmi nasıl önerebilir?', [
        'Benzer seçimler yapan kişilere bakarak',
        'Filmi izleyip beğenerek',
        'Yönetmene danışarak',
        'Her zaman en yeni ve en pahalı filmi seçerek',
      ], 0),
      Question('İzleme süresini ölçüt almanın sorunu nedir?', [
        'Sürenin ölçülememesi',
        'Kısa içeriklerin uygulamadan tamamen kaldırılması',
        'Uzun izlemenin memnuniyet anlamına gelmemesi',
        'Sistemin yavaşlaması',
      ], 2),
      Question('Yazar insanların dar bir çevreye kapanması konusunda ne diyor?', [
        'Kesin olarak kanıtlandığını',
        'Hiç yaşanmadığını',
        'Yalnızca küçük çocuklarda görüldüğünü',
        'Etkinin boyutunun tartışmalı olduğunu',
      ], 3),
      Question('Yazarın öneri sistemlerine tutumu nedir?', [
        'Tamamen karşıdır',
        'Yararlı bulur ama denetimin bizde kalmasını ister',
        'Zaman kazanmak için her öneriye uyulmasını ister',
        'Konuyu önemsiz bulur',
      ], 1),
    ],
  ),
];
