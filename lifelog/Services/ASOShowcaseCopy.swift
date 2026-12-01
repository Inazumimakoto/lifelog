#if DEBUG && targetEnvironment(simulator)
/// Sample content for ASO captures. Each entry requires a value for every showcase language.
struct ASOShowcaseCopy {
    let ja: String
    let en: String
    let ko: String
    let zhHans: String
    let zhHant: String
    let de: String
    let fr: String
    let es: String
    let ptBR: String
    let th: String
    let it: String
    let vi: String
    let id: String

    // MARK: - Categories and tags

    static let work = Self(
        ja: "仕事", en: "Work", ko: "업무", zhHans: "工作", zhHant: "工作", de: "Arbeit", fr: "Travail", es: "Trabajo",
        ptBR: "Trabalho", th: "งาน", it: "Lavoro", vi: "Công việc", id: "Pekerjaan"
    )

    static let personal = Self(
        ja: "プライベート", en: "Personal", ko: "개인", zhHans: "个人", zhHant: "個人", de: "Privat", fr: "Perso",
        es: "Personal", ptBR: "Pessoal", th: "ส่วนตัว", it: "Personale", vi: "Cá nhân", id: "Pribadi"
    )

    static let health = Self(
        ja: "健康", en: "Health", ko: "건강", zhHans: "健康", zhHant: "健康", de: "Gesundheit", fr: "Santé", es: "Salud",
        ptBR: "Saúde", th: "สุขภาพ", it: "Salute", vi: "Sức khỏe", id: "Kesehatan"
    )

    static let travel = Self(
        ja: "旅行", en: "Travel", ko: "여행", zhHans: "旅行", zhHant: "旅行", de: "Reisen", fr: "Voyages", es: "Viajes",
        ptBR: "Viagens", th: "ท่องเที่ยว", it: "Viaggi", vi: "Du lịch", id: "Perjalanan"
    )

    static let study = Self(
        ja: "学習", en: "Study", ko: "학습", zhHans: "学习", zhHant: "學習", de: "Lernen", fr: "Études", es: "Estudios",
        ptBR: "Estudos", th: "การเรียน", it: "Studio", vi: "Học tập", id: "Belajar"
    )

    static let cafe = Self(
        ja: "カフェ", en: "Cafe", ko: "카페", zhHans: "咖啡馆", zhHant: "咖啡廳", de: "Café", fr: "Café", es: "Cafetería",
        ptBR: "Cafeteria", th: "คาเฟ่", it: "Caffè", vi: "Quán cà phê", id: "Kedai kopi"
    )

    static let food = Self(
        ja: "ご飯", en: "Food", ko: "맛집", zhHans: "美食", zhHant: "美食", de: "Essen", fr: "Cuisine", es: "Comida",
        ptBR: "Comida", th: "ของกิน", it: "Cucina", vi: "Ẩm thực", id: "Kuliner"
    )

    static let fitness = Self(
        ja: "運動", en: "Fitness", ko: "운동", zhHans: "运动", zhHant: "運動", de: "Sport", fr: "Sport", es: "Deporte",
        ptBR: "Exercício", th: "ออกกำลังกาย", it: "Sport", vi: "Thể thao", id: "Olahraga"
    )

    static let sights = Self(
        ja: "観光", en: "Sightseeing", ko: "관광", zhHans: "观光", zhHant: "觀光", de: "Ausflüge", fr: "Visites",
        es: "Turismo", ptBR: "Passeios", th: "เที่ยวชม", it: "Visite", vi: "Tham quan", id: "Wisata"
    )

    static let friends = Self(
        ja: "友人", en: "Friends", ko: "친구", zhHans: "朋友", zhHant: "朋友", de: "Freunde", fr: "Amis", es: "Amigos",
        ptBR: "Amigos", th: "เพื่อน", it: "Amici", vi: "Bạn bè", id: "Teman"
    )

    static let studying = Self(
        ja: "勉強", en: "Study", ko: "공부", zhHans: "学习", zhHant: "學習", de: "Lernen", fr: "Études", es: "Estudio",
        ptBR: "Estudo", th: "อ่านหนังสือ", it: "Studio", vi: "Học tập", id: "Belajar"
    )

    static let shopping = Self(
        ja: "買い物", en: "Shopping", ko: "쇼핑", zhHans: "购物", zhHant: "購物", de: "Einkaufen", fr: "Courses",
        es: "Compras", ptBR: "Compras", th: "ซื้อของ", it: "Acquisti", vi: "Mua sắm", id: "Belanja"
    )

    // MARK: - Diary places and entries

    static let daikanyamaCafe = Self(
        ja: "代官山カフェ", en: "Daikanyama Cafe", ko: "다이칸야마 카페", zhHans: "代官山咖啡馆", zhHant: "代官山咖啡廳",
        de: "Café in Daikanyama", fr: "Café de Daikanyama", es: "Cafetería de Daikanyama",
        ptBR: "Café em Daikanyama", th: "คาเฟ่ย่านไดคันยามะ", it: "Caffè a Daikanyama",
        vi: "Quán cà phê ở Daikanyama", id: "Kedai kopi Daikanyama"
    )

    static let shibuyaTokyo = Self(
        ja: "東京都渋谷区", en: "Shibuya, Tokyo", ko: "도쿄 시부야", zhHans: "东京涉谷", zhHant: "東京澀谷", de: "Shibuya, Tokio",
        fr: "Shibuya, Tokyo", es: "Shibuya, Tokio", ptBR: "Shibuya, Tóquio", th: "ชิบูย่า โตเกียว",
        it: "Shibuya, Tokyo", vi: "Shibuya, Tokyo", id: "Shibuya, Tokyo"
    )

    static let croissantMorning = Self(
        ja: "朝から気持ちよく晴れた日。焼きたてのクロワッサンとラテで一日の計画を立てた。",
        en: "Sunny morning start. Planned my day over a warm croissant and latte.",
        ko: "맑은 아침. 갓 구운 크루아상과 라떼로 하루 계획을 세웠다.", zhHans: "晴朗的早晨，一边享用可颂和拿铁一边规划今天。",
        zhHant: "晴朗的早晨，一邊享用可頌和拿鐵一邊規劃今天。",
        de: "Beim Frühstück in der Sonne habe ich meinen Tag geplant. Das Croissant war noch warm.",
        fr: "J’ai préparé ma journée au soleil, avec un croissant tout chaud et un café au lait.",
        es: "He planeado el día al sol, con un cruasán recién hecho y un café con leche.",
        ptBR: "Planejei o dia tomando um café com leite e comendo um croissant quentinho ao sol.",
        th: "เช้านี้แดดดี นั่งจิบลาเต้ กินครัวซองต์อุ่น ๆ แล้ววางแผนสำหรับวันนี้",
        it: "Ho fatto colazione al sole con un cornetto caldo e ho organizzato la giornata.",
        vi: "Sáng nay trời nắng. Vừa ăn bánh sừng bò nóng vừa lên kế hoạch cho cả ngày.",
        id: "Pagi ini cerah. Sambil menikmati kopi susu dan roti hangat, kususun rencana hari ini."
    )

    static let yoyogiPark = Self(
        ja: "代々木公園", en: "Yoyogi Park", ko: "요요기 공원", zhHans: "代代木公园", zhHant: "代代木公園", de: "Yoyogi-Park",
        fr: "Parc Yoyogi", es: "Parque Yoyogi", ptBR: "Parque Yoyogi", th: "สวนโยโยงิ", it: "Parco Yoyogi",
        vi: "Công viên Yoyogi", id: "Taman Yoyogi"
    )

    static let sunlitWalk = Self(
        ja: "並木道が木漏れ日で最高にきれいだった。朝の散歩だけで頭がすっきりする。", en: "Morning walk through sunlit trees cleared my mind.",
        ko: "햇살이 비치는 가로수길 산책으로 머리가 맑아졌다.", zhHans: "阳光洒满林荫道，晨间散步让人神清气爽。", zhHant: "陽光灑滿林蔭道，晨間散步讓人神清氣爽。",
        de: "Der Morgenspaziergang unter den Bäumen hat mir den Kopf frei gemacht.",
        fr: "La lumière filtrait entre les arbres. Cette balade m’a fait du bien.",
        es: "El sol se colaba entre los árboles. El paseo me ha despejado la cabeza.",
        ptBR: "Caminhar de manhã entre as árvores me ajudou a clarear as ideias.",
        th: "แสงเช้าลอดแนวต้นไม้ เดินเล่นสักพักก็รู้สึกหัวโล่งขึ้น",
        it: "La passeggiata tra gli alberi al sole mi ha schiarito le idee.",
        vi: "Đi dạo dưới hàng cây ngập nắng, thấy đầu óc nhẹ hẳn.",
        id: "Jalan pagi di bawah pepohonan membuat pikiran terasa segar."
    )

    static let omotesandoBistro = Self(
        ja: "表参道ビストロ", en: "Omotesando Bistro", ko: "오모테산도 비스트로", zhHans: "表参道小酒馆", zhHant: "表參道小酒館",
        de: "Bistro in Omotesando", fr: "Bistrot d’Omotesando", es: "Bistró de Omotesando",
        ptBR: "Bistrô em Omotesando", th: "ร้านอาหารย่านโอโมเตะซันโด", it: "Bistrot a Omotesando",
        vi: "Quán ăn ở Omotesando", id: "Rumah makan Omotesando"
    )

    static let minatoTokyo = Self(
        ja: "東京都港区", en: "Minato, Tokyo", ko: "도쿄 미나토", zhHans: "东京港区", zhHant: "東京港區", de: "Minato, Tokio",
        fr: "Minato, Tokyo", es: "Minato, Tokio", ptBR: "Minato, Tóquio", th: "มินาโตะ โตเกียว",
        it: "Minato, Tokyo", vi: "Minato, Tokyo", id: "Minato, Tokyo"
    )

    static let pastaLunch = Self(
        ja: "友人とランチ。トマトとバジルのパスタが絶品で、気づいたら2時間話し込んでいた。",
        en: "Great pasta lunch with a friend—talked for two hours straight.",
        ko: "친구와 파스타 런치. 이야기하다 보니 어느새 두 시간이 지났다.", zhHans: "和朋友吃午餐，番茄罗勒意面超赞，一聊就是两小时。",
        zhHant: "和朋友吃午餐，番茄羅勒義麵超讚，一聊就是兩小時。",
        de: "Pasta mit Tomaten und Basilikum zum Mittag. Wir haben zwei Stunden geplaudert.",
        fr: "Des pâtes tomate-basilic et deux heures à discuter avec une amie.",
        es: "Pasta con tomate y albahaca. Mi amiga y yo nos hemos pasado dos horas charlando.",
        ptBR: "Almocei uma massa com tomate e manjericão. A conversa com minha amiga durou duas horas.",
        th: "พาสตามะเขือเทศกับโหระพาอร่อยมาก คุยกับเพื่อนเพลินไปสองชั่วโมง",
        it: "Pasta al pomodoro e basilico. Due ore di chiacchiere con un’amica sono volate.",
        vi: "Ăn mì Ý rồi ngồi nói chuyện với bạn, thoáng cái đã hai tiếng.",
        id: "Makan siang bersama teman. Tak terasa kami mengobrol dua jam."
    )

    static let kiyosumiRoastery = Self(
        ja: "清澄白河ロースタリー", en: "Kiyosumi Roastery", ko: "기요스미 로스터리", zhHans: "清澄白河烘焙咖啡", zhHant: "清澄白河烘焙咖啡",
        de: "Rösterei in Kiyosumi", fr: "Brûlerie de Kiyosumi", es: "Tostadero de Kiyosumi",
        ptBR: "Torrefação em Kiyosumi", th: "โรงคั่วกาแฟคิโยซูมิ", it: "Torrefazione di Kiyosumi",
        vi: "Tiệm rang cà phê Kiyosumi", id: "Kedai sangrai Kiyosumi"
    )

    static let kotoTokyo = Self(
        ja: "東京都江東区", en: "Koto, Tokyo", ko: "도쿄 고토", zhHans: "东京江东", zhHant: "東京江東", de: "Kōtō, Tokio",
        fr: "Kōtō, Tokyo", es: "Kōtō, Tokio", ptBR: "Kōtō, Tóquio", th: "โคโตะ โตเกียว", it: "Kōtō, Tokyo",
        vi: "Kōtō, Tokyo", id: "Koto, Tokyo"
    )

    static let matchaReading = Self(
        ja: "静かな和カフェで抹茶ラテとプリン。読書の続きがすごく捗った。", en: "Quiet cafe afternoon with matcha latte and reading.",
        ko: "조용한 카페에서 말차 라떼와 함께 독서에 집중했다.", zhHans: "安静的咖啡馆里喝着抹茶拿铁看书，效率很高。", zhHant: "安靜的咖啡廳裡喝著抹茶拿鐵看書，效率很高。",
        de: "Ein ruhiger Nachmittag mit Matcha und einem guten Buch.",
        fr: "Un après-midi tranquille avec un thé matcha et mon livre.",
        es: "Una tarde tranquila de lectura con un té matcha.",
        ptBR: "Passei a tarde lendo e tomando chá verde no sossego.",
        th: "บ่ายนี้ร้านเงียบดี ได้นั่งอ่านหนังสือพร้อมจิบมัทฉะ",
        it: "Un pomeriggio tranquillo tra un tè matcha e un bel libro.",
        vi: "Quán yên tĩnh, vừa nhâm nhi trà xanh vừa đọc sách.",
        id: "Sore yang tenang, ditemani teh hijau dan buku bacaan."
    )

    static let marunouchiOffice = Self(
        ja: "丸の内オフィス", en: "Marunouchi Studio", ko: "마루노우치 오피스", zhHans: "丸之内工作室", zhHant: "丸之內工作室",
        de: "Büro in Marunouchi", fr: "Bureau de Marunouchi", es: "Oficina de Marunouchi",
        ptBR: "Escritório em Marunouchi", th: "ออฟฟิศย่านมารุโนะอุจิ", it: "Ufficio a Marunouchi",
        vi: "Văn phòng ở Marunouchi", id: "Kantor Marunouchi"
    )

    static let chiyodaTokyo = Self(
        ja: "東京都千代田区", en: "Chiyoda, Tokyo", ko: "도쿄 지요다", zhHans: "东京千代田", zhHant: "東京千代田",
        de: "Chiyoda, Tokio", fr: "Chiyoda, Tokyo", es: "Chiyoda, Tokio", ptBR: "Chiyoda, Tóquio",
        th: "ชิโยดะ โตเกียว", it: "Chiyoda, Tokyo", vi: "Chiyoda, Tokyo", id: "Chiyoda, Tokyo"
    )

    static let morningSlides = Self(
        ja: "午前中に資料を書き終えて気持ちよくスタート。", en: "Finished the slide deck before noon.", ko: "오전에 자료를 깔끔하게 마무리했다.",
        zhHans: "上午顺利完成方案，心情轻松。", zhHant: "上午順利完成方案，心情輕鬆。",
        de: "Die Präsentation war schon vor dem Mittagessen fertig.",
        fr: "J’ai bouclé ma présentation avant midi.", es: "He terminado la presentación antes de comer.",
        ptBR: "Terminei a apresentação antes do almoço.", th: "ทำสไลด์เสร็จก่อนพักเที่ยงพอดี",
        it: "Ho finito la presentazione prima di pranzo.", vi: "Đã làm xong bài thuyết trình trước bữa trưa.",
        id: "Presentasiku sudah selesai sebelum makan siang."
    )

    static let yuigahamaBeach = Self(
        ja: "由比ヶ浜海岸", en: "Yuigahama Beach", ko: "유이가하마 해변", zhHans: "由比滨海岸", zhHant: "由比濱海岸",
        de: "Strand von Yuigahama", fr: "Plage de Yuigahama", es: "Playa de Yuigahama",
        ptBR: "Praia de Yuigahama", th: "หาดยูอิงาฮามะ", it: "Spiaggia di Yuigahama", vi: "Bãi biển Yuigahama",
        id: "Pantai Yuigahama"
    )

    static let kamakuraKanagawa = Self(
        ja: "神奈川県鎌倉市", en: "Kamakura, Kanagawa", ko: "가나가와 가마쿠라", zhHans: "神奈川镰仓", zhHant: "神奈川鎌倉",
        de: "Kamakura, Kanagawa", fr: "Kamakura, Kanagawa", es: "Kamakura, Kanagawa", ptBR: "Kamakura, Kanagawa",
        th: "คามาคุระ คานางาวะ", it: "Kamakura, Kanagawa", vi: "Kamakura, Kanagawa", id: "Kamakura, Kanagawa"
    )

    static let kamakuraWeekend = Self(
        ja: "週末の鎌倉ドライブ。穏やかな波の音を聞きながら海辺を散歩した。", en: "Weekend drive to Kamakura—peaceful walk by the ocean.",
        ko: "주말 가마쿠라 드라이브. 잔잔한 파도 소리를 들으며 산책했다.", zhHans: "周末自驾去镰仓，在海边散步听浪。", zhHant: "週末自駕去鎌倉，在海邊散步聽浪。",
        de: "Wochenendausflug nach Kamakura. Beim Strandspaziergang waren nur die Wellen zu hören.",
        fr: "En balade à Kamakura ce week-end, avec le bruit des vagues pour compagnie.",
        es: "Escapada a Kamakura y un paseo por la playa al son de las olas.",
        ptBR: "Fui a Kamakura no fim de semana e caminhei na praia ouvindo as ondas.",
        th: "สุดสัปดาห์นี้ขับรถมาคามาคุระ ได้เดินฟังเสียงคลื่นริมทะเล",
        it: "Gita a Kamakura nel fine settimana e passeggiata in riva al mare.",
        vi: "Cuối tuần ghé Kamakura, vừa đi dọc bờ biển vừa nghe tiếng sóng.",
        id: "Akhir pekan di Kamakura. Aku menyusuri pantai sambil mendengarkan ombak."
    )

    static let enodenCoast = Self(
        ja: "江ノ電沿線", en: "Enoden Coastline", ko: "에노덴 해안길", zhHans: "江之电海岸线", zhHant: "江之電海岸線",
        de: "Küstenbahn Enoden", fr: "Ligne côtière Enoden", es: "Tren costero de Enoden",
        ptBR: "Trem costeiro de Enoden", th: "รถไฟเลียบทะเลเอโนะเด็น", it: "Ferrovia costiera Enoden",
        vi: "Đường tàu ven biển Enoden", id: "Jalur pesisir Enoden"
    )

    static let kamakura = Self(
        ja: "神奈川県鎌倉市", en: "Kamakura", ko: "가마쿠라", zhHans: "镰仓", zhHant: "鎌倉", de: "Kamakura", fr: "Kamakura",
        es: "Kamakura", ptBR: "Kamakura", th: "คามาคุระ", it: "Kamakura", vi: "Kamakura", id: "Kamakura"
    )

    static let trainSea = Self(
        ja: "車窓から見える青い海が最高だった。", en: "Blue ocean views right outside the train window.",
        ko: "기차 창밖으로 펼쳐진 푸른 바다가 정말 멋졌다.", zhHans: "电车窗外的蓝海太治愈了。", zhHant: "電車窗外的藍海太療癒了。",
        de: "Vom Zugfenster aus war das tiefblaue Meer zu sehen.",
        fr: "Depuis le train, la mer était d’un bleu incroyable.",
        es: "Desde el tren se veía el mar de un azul intenso.", ptBR: "O mar azul aparecia pela janela do trem.",
        th: "มองออกไปนอกหน้าต่างรถไฟ เห็นทะเลสีฟ้าตลอดทาง",
        it: "Dal finestrino del treno si vedeva il mare blu.", vi: "Nhìn qua cửa sổ tàu thấy biển xanh ngắt.",
        id: "Laut biru terlihat jelas dari jendela kereta."
    )

    static let jiyugaokaBakery = Self(
        ja: "自由が丘パティスリー", en: "Jiyugaoka Bakery", ko: "지유가오카 베이커리", zhHans: "自由之丘甜品店", zhHant: "自由之丘甜點店",
        de: "Konditorei in Jiyugaoka", fr: "Pâtisserie de Jiyugaoka", es: "Pastelería de Jiyugaoka",
        ptBR: "Confeitaria em Jiyugaoka", th: "ร้านขนมจิยูกาโอกะ", it: "Pasticceria di Jiyugaoka",
        vi: "Tiệm bánh Jiyugaoka", id: "Toko kue Jiyugaoka"
    )

    static let meguroTokyo = Self(
        ja: "東京都目黒区", en: "Meguro, Tokyo", ko: "도쿄 메구로", zhHans: "东京目黑", zhHant: "東京目黑", de: "Meguro, Tokio",
        fr: "Meguro, Tokyo", es: "Meguro, Tokio", ptBR: "Meguro, Tóquio", th: "เมงุโระ โตเกียว",
        it: "Meguro, Tokyo", vi: "Meguro, Tokyo", id: "Meguro, Tokyo"
    )

    static let strawberryTart = Self(
        ja: "苺タルトを購入。午後のご褒美にぴったりの甘さ。", en: "Picked up a fresh strawberry tart for the afternoon.",
        ko: "딸기 타르트로 기분 전환.", zhHans: "买了草莓塔当下午茶。", zhHant: "買了草莓塔當下午茶。",
        de: "Für den Nachmittag habe ich ein Erdbeertörtchen mitgenommen.",
        fr: "Une tartelette aux fraises pour le goûter.",
        es: "He comprado una tartaleta de fresa para merendar.",
        ptBR: "Comprei uma tortinha de morango para o lanche da tarde.",
        th: "ซื้อทาร์ตสตรอว์เบอร์รีไว้กินตอนบ่าย", it: "Ho preso una crostatina alle fragole per merenda.",
        vi: "Mua một chiếc bánh dâu cho bữa xế.", id: "Kubeli pai stroberi untuk camilan sore."
    )

    static let nakameguroDiner = Self(
        ja: "中目黒の定食屋", en: "Nakameguro Diner", ko: "나카메구로 식당", zhHans: "中目黑定食店", zhHant: "中目黑定食店",
        de: "Lokal in Nakameguro", fr: "Cantine de Nakameguro", es: "Restaurante de Nakameguro",
        ptBR: "Restaurante em Nakameguro", th: "ร้านข้าวย่านนากาเมงุโระ", it: "Trattoria a Nakameguro",
        vi: "Quán cơm ở Nakameguro", id: "Warung makan Nakameguro"
    )

    static let salmonLunch = Self(
        ja: "焼き鮭定食でしっかり栄養補給。", en: "Healthy grilled salmon lunch.", ko: "든든한 연어 정식으로 점심 해결.",
        zhHans: "吃了一顿营养均衡的烤三文鱼定食。", zhHant: "吃了一頓營養均衡的烤鮭魚定食。",
        de: "Heute gab es gegrillten Lachs zum Mittagessen.", fr: "Du saumon grillé pour le déjeuner.",
        es: "Hoy he comido salmón a la plancha.", ptBR: "Salmão grelhado no almoço de hoje.",
        th: "มื้อเที่ยงวันนี้เป็นข้าวปลาแซลมอนย่าง", it: "A pranzo ho preso il salmone alla griglia.",
        vi: "Trưa nay ăn cơm với cá hồi nướng.", id: "Makan siang hari ini nasi dan salmon panggang."
    )

    static let meguroRiver = Self(
        ja: "目黒川沿い", en: "Meguro River", ko: "메구로강 산책로", zhHans: "目黑川沿岸", zhHant: "目黑川沿岸", de: "Am Meguro-Fluss",
        fr: "Berges de la Meguro", es: "Río Meguro", ptBR: "Rio Meguro", th: "ริมแม่น้ำเมงุโระ",
        it: "Fiume Meguro", vi: "Sông Meguro", id: "Sungai Meguro"
    )

    static let riverSunset = Self(
        ja: "夕焼けが川面に映ってきれいだった。", en: "Golden sunset reflected along the river.", ko: "노을이 강물에 비쳐 정말 예뻤다.",
        zhHans: "晚霞映在河面上非常美。", zhHant: "晚霞映在河面上非常美。", de: "Das Abendrot hat sich im Fluss gespiegelt.",
        fr: "Le ciel du soir se reflétait dans la rivière.", es: "El atardecer se reflejaba en el río.",
        ptBR: "O pôr do sol se refletia no rio.", th: "แสงยามเย็นสะท้อนผิวน้ำสวยมาก",
        it: "Il tramonto si specchiava nel fiume.", vi: "Ráng chiều soi bóng trên mặt sông.",
        id: "Cahaya senja terpantul di sungai."
    )

    static let homeDesk = Self(
        ja: "自宅ワークスペース", en: "Home Workspace", ko: "홈 오피스", zhHans: "居家书房", zhHant: "居家書房", de: "Arbeitszimmer",
        fr: "Bureau à la maison", es: "Despacho en casa", ptBR: "Escritório de casa", th: "มุมทำงานที่บ้าน",
        it: "Studio di casa", vi: "Góc làm việc ở nhà", id: "Ruang kerja di rumah"
    )

    static let setagayaTokyo = Self(
        ja: "東京都世田谷区", en: "Setagaya, Tokyo", ko: "도쿄 세타가야", zhHans: "东京世田谷", zhHant: "東京世田谷",
        de: "Setagaya, Tokio", fr: "Setagaya, Tokyo", es: "Setagaya, Tokio", ptBR: "Setagaya, Tóquio",
        th: "เซตากายะ โตเกียว", it: "Setagaya, Tokyo", vi: "Setagaya, Tokyo", id: "Setagaya, Tokyo"
    )

    static let homeFocus = Self(
        ja: "部屋をリセットして在宅ワークに集中できた。", en: "Deep focus day working from home.", ko: "책상을 정리하고 재택근무에 집중했다.",
        zhHans: "整理好桌面后居家办公很专注。", zhHant: "整理好桌面後居家辦公很專注。",
        de: "Schreibtisch aufgeräumt und in Ruhe von zu Hause gearbeitet.",
        fr: "Mon bureau rangé, j’ai pu travailler au calme.",
        es: "He ordenado el escritorio y he podido trabajar a gusto.",
        ptBR: "Arrumei a mesa e consegui trabalhar com calma em casa.",
        th: "จัดโต๊ะเรียบร้อยแล้ว วันนี้เลยทำงานที่บ้านได้เต็มที่",
        it: "Ho riordinato la scrivania e lavorato con calma da casa.",
        vi: "Dọn lại bàn xong, làm việc ở nhà tập trung hẳn.",
        id: "Setelah merapikan meja, aku bisa bekerja dengan tenang."
    )

    static let roppongiMuseum = Self(
        ja: "六本木アート美術館", en: "Roppongi Art Museum", ko: "롯폰기 미술관", zhHans: "六本木美术馆", zhHant: "六本木美術館",
        de: "Kunstmuseum in Roppongi", fr: "Musée d’art de Roppongi", es: "Museo de arte de Roppongi",
        ptBR: "Museu de arte de Roppongi", th: "พิพิธภัณฑ์ศิลปะรปปงงิ", it: "Museo d’arte di Roppongi",
        vi: "Bảo tàng mỹ thuật Roppongi", id: "Museum seni Roppongi"
    )

    static let artExhibition = Self(
        ja: "展示空間が美しくていい刺激をもらえた。", en: "Inspiring weekend art exhibition.", ko: "빛이 아름다운 전시 공간에서 영감을 얻었다.",
        zhHans: "很棒的美术展，收获满满灵感。", zhHant: "很棒的美術展，收穫滿滿靈感。", de: "Die Ausstellung hat mir neue Ideen gegeben.",
        fr: "Cette exposition m’a donné plein d’idées.", es: "La exposición me ha dado un montón de ideas.",
        ptBR: "Saí da exposição com várias ideias novas.", th: "ชมนิทรรศการแล้วได้ไอเดียใหม่กลับมาเพียบ",
        it: "La mostra mi ha dato un sacco di idee.", vi: "Xem triển lãm xong, mình có thêm bao ý tưởng mới.",
        id: "Pameran tadi memberiku banyak ide baru."
    )

    static let yokohamaBay = Self(
        ja: "横浜みなとみらい", en: "Yokohama Bay", ko: "요코하마 미나토미라이", zhHans: "横滨港未来", zhHant: "橫濱港未來",
        de: "Bucht von Yokohama", fr: "Baie de Yokohama", es: "Bahía de Yokohama", ptBR: "Baía de Yokohama",
        th: "อ่าวโยโกฮามะ", it: "Baia di Yokohama", vi: "Vịnh Yokohama", id: "Teluk Yokohama"
    )

    static let yokohama = Self(
        ja: "神奈川県横浜市", en: "Yokohama", ko: "요코하마", zhHans: "横滨", zhHant: "橫濱", de: "Yokohama", fr: "Yokohama",
        es: "Yokohama", ptBR: "Yokohama", th: "โยโกฮามะ", it: "Yokohama", vi: "Yokohama", id: "Yokohama"
    )

    static let bayBreeze = Self(
        ja: "青空と海風。赤レンガ倉庫まで歩いて気分転換できた。", en: "Clear skies and ocean breeze by the bay.",
        ko: "맑은 하늘과 바닷바람을 맞으며 산책했다.", zhHans: "蓝天配海风，在海滨散步很放松。", zhHant: "藍天配海風，在海濱散步很放鬆。",
        de: "Blauer Himmel und eine frische Brise am Hafen.",
        fr: "Du ciel bleu et une brise marine sur les quais.",
        es: "Cielo despejado y brisa marina junto al puerto.", ptBR: "Céu azul e brisa do mar na baía.",
        th: "ท้องฟ้าสดใส ลมทะเลที่อ่าวเย็นสบาย", it: "Cielo limpido e brezza marina al porto.",
        vi: "Trời xanh, gió biển mát rượi bên vịnh.", id: "Langit cerah dan angin laut yang sejuk di teluk."
    )

    static let jimbochoBooks = Self(
        ja: "神保町の独立書店", en: "Jimbocho Bookstore", ko: "진보초 독립서점", zhHans: "神保町独立书店", zhHant: "神保町獨立書店",
        de: "Buchladen in Jimbocho", fr: "Librairie de Jimbocho", es: "Librería de Jimbocho",
        ptBR: "Livraria em Jimbocho", th: "ร้านหนังสือจิมโบโจ", it: "Libreria di Jimbocho",
        vi: "Hiệu sách Jimbocho", id: "Toko buku Jimbocho"
    )

    static let designBooks = Self(
        ja: "デザイン書とエッセイを2冊購入。", en: "Picked up two design books.", ko: "디자인 책과 에세이를 두 권 샀다.",
        zhHans: "买了两本很想看的设计书。", zhHant: "買了兩本很想看的設計書。", de: "Zwei Bücher über Gestaltung für zu Hause gefunden.",
        fr: "Je repars avec deux livres sur le graphisme.", es: "Me he llevado dos libros de diseño.",
        ptBR: "Encontrei dois livros de design para ler em casa.",
        th: "ได้หนังสือเรื่องการออกแบบกลับบ้านสองเล่ม", it: "Ho preso due libri di grafica.",
        vi: "Mua được hai cuốn sách về thiết kế.", id: "Aku menemukan dua buku tentang desain."
    )

    static let komazawaPark = Self(
        ja: "駒沢公園", en: "Komazawa Park", ko: "고마자와 공원", zhHans: "驹泽公园", zhHant: "駒澤公園", de: "Komazawa-Park",
        fr: "Parc de Komazawa", es: "Parque de Komazawa", ptBR: "Parque Komazawa", th: "สวนโคมาซาวะ",
        it: "Parco di Komazawa", vi: "Công viên Komazawa", id: "Taman Komazawa"
    )

    static let setagaya = Self(
        ja: "東京都世田谷区", en: "Setagaya", ko: "세타가야", zhHans: "世田谷", zhHant: "世田谷", de: "Setagaya", fr: "Setagaya",
        es: "Setagaya", ptBR: "Setagaya", th: "เซตากายะ", it: "Setagaya", vi: "Setagaya", id: "Setagaya"
    )

    static let morningFiveKmNote = Self(
        ja: "朝の5kmラン。朝日を浴びてエネルギー満タン。", en: "Refreshing 5K morning run.", ko: "상쾌한 아침 5km 러닝 완료.",
        zhHans: "晨跑 5 公里，精力充沛。", zhHant: "晨跑 5 公里，精力充沛。", de: "Fünf Kilometer in der Morgensonne gelaufen.",
        fr: "Cinq kilomètres de course au soleil levant.", es: "Cinco kilómetros corriendo al amanecer.",
        ptBR: "Corri cinco quilômetros no sol da manhã.", th: "เช้านี้วิ่งรับแดดไปห้ากิโลเมตร",
        it: "Cinque chilometri di corsa al sole del mattino.", vi: "Chạy được năm cây số dưới nắng sớm.",
        id: "Lari lima kilometer di bawah matahari pagi."
    )

    static let yoyogiBakery = Self(
        ja: "代々木八幡ベーカリー", en: "Yoyogi Bakery", ko: "요요기 베이커리", zhHans: "代代木面包房", zhHant: "代代木麵包店",
        de: "Bäckerei in Yoyogi", fr: "Boulangerie de Yoyogi", es: "Panadería de Yoyogi",
        ptBR: "Padaria em Yoyogi", th: "ร้านขนมปังโยโยงิ", it: "Panificio di Yoyogi", vi: "Lò bánh mì Yoyogi",
        id: "Toko roti Yoyogi"
    )

    static let shibuya = Self(
        ja: "東京都渋谷区", en: "Shibuya", ko: "시부야", zhHans: "涉谷", zhHant: "澀谷", de: "Shibuya", fr: "Shibuya",
        es: "Shibuya", ptBR: "Shibuya", th: "ชิบูย่า", it: "Shibuya", vi: "Shibuya", id: "Shibuya"
    )

    static let freshBread = Self(
        ja: "焼きたてのパンを購入。", en: "Freshly baked sourdough and pastries.", ko: "갓 구운 빵을 사 왔다.",
        zhHans: "买了刚出炉的手工面包。", zhHant: "買了剛出爐的手工麵包。", de: "Das Brot war noch warm, als ich es gekauft habe.",
        fr: "Le pain sortait tout juste du four.", es: "El pan aún estaba caliente cuando lo he comprado.",
        ptBR: "Comprei pão que tinha acabado de sair do forno.", th: "ได้ขนมปังเพิ่งอบเสร็จใหม่ ๆ",
        it: "Il pane era appena uscito dal forno.", vi: "Mua được ổ bánh mì vừa mới ra lò.",
        id: "Rotinya masih hangat saat kubeli."
    )

    static let shinjukuGarden = Self(
        ja: "新宿御苑", en: "Shinjuku Gyoen", ko: "신주쿠 교엔", zhHans: "新宿御苑", zhHant: "新宿御苑",
        de: "Nationalgarten Shinjuku", fr: "Jardin de Shinjuku", es: "Jardín de Shinjuku",
        ptBR: "Jardim de Shinjuku", th: "สวนชินจูกุเกียวเอน", it: "Giardino di Shinjuku",
        vi: "Vườn quốc gia Shinjuku", id: "Taman Shinjuku Gyoen"
    )

    static let shinjuku = Self(
        ja: "東京都新宿区", en: "Shinjuku", ko: "신주쿠", zhHans: "新宿", zhHant: "新宿", de: "Shinjuku", fr: "Shinjuku",
        es: "Shinjuku", ptBR: "Shinjuku", th: "ชินจูกุ", it: "Shinjuku", vi: "Shinjuku", id: "Shinjuku"
    )

    static let lawnPicnic = Self(
        ja: "芝生の上でのんびりピクニック。", en: "Relaxing lawn picnic with iced coffee.", ko: "잔디밭에서 여유로운 피크닉.",
        zhHans: "在草坪上悠闲野餐。", zhHant: "在草坪上悠閒野餐。", de: "Picknick auf der Wiese mit einem Eiskaffee.",
        fr: "Un pique-nique sur l’herbe avec un café glacé.",
        es: "Pícnic sobre el césped con un café con hielo.", ptBR: "Piquenique no gramado com café gelado.",
        th: "นั่งปิกนิกบนสนามหญ้า จิบกาแฟเย็นสบาย ๆ", it: "Un picnic sul prato con un caffè freddo.",
        vi: "Trải thảm trên cỏ, nhâm nhi cà phê đá.", id: "Piknik di rumput sambil menikmati es kopi."
    )

    static let ebisuBistro = Self(
        ja: "恵比寿ビストロ", en: "Ebisu Bistro", ko: "에비스 비스트로", zhHans: "惠比寿餐厅", zhHant: "惠比壽餐廳",
        de: "Bistro in Ebisu", fr: "Bistrot d’Ebisu", es: "Bistró de Ebisu", ptBR: "Bistrô em Ebisu",
        th: "ร้านอาหารย่านเอบิสุ", it: "Bistrot di Ebisu", vi: "Quán ăn ở Ebisu", id: "Rumah makan Ebisu"
    )

    static let ebisuTokyo = Self(
        ja: "東京都渋谷区", en: "Ebisu, Tokyo", ko: "도쿄 에비스", zhHans: "东京惠比寿", zhHant: "東京惠比壽", de: "Ebisu, Tokio",
        fr: "Ebisu, Tokyo", es: "Ebisu, Tokio", ptBR: "Ebisu, Tóquio", th: "เอบิสุ โตเกียว", it: "Ebisu, Tokyo",
        vi: "Ebisu, Tokyo", id: "Ebisu, Tokyo"
    )

    static let teamCelebration = Self(
        ja: "プロジェクト打ち上げディナー。", en: "Team celebration dinner.", ko: "프로젝트 마무리 저녁 모임.", zhHans: "项目庆功晚餐。",
        zhHant: "專案慶功晚餐。", de: "Beim Abendessen haben wir den Projektabschluss gefeiert.",
        fr: "Un dîner ensemble pour fêter la fin du projet.",
        es: "Cena con el equipo para celebrar el fin del proyecto.",
        ptBR: "Jantamos juntos para comemorar o fim do projeto.",
        th: "กินข้าวเย็นฉลองปิดโครงการกับเพื่อนร่วมงาน",
        it: "Cena con la squadra per festeggiare la fine del progetto.",
        vi: "Cả nhóm ăn tối mừng hoàn thành dự án.",
        id: "Makan malam bersama tim untuk merayakan selesainya proyek."
    )

    static let futakoPark = Self(
        ja: "二子玉川公園", en: "Futako Park", ko: "후타코타마가와 공원", zhHans: "二子玉川公园", zhHant: "二子玉川公園",
        de: "Futakotamagawa-Park", fr: "Parc de Futakotamagawa", es: "Parque de Futakotamagawa",
        ptBR: "Parque Futakotamagawa", th: "สวนฟุตาโกะทามากาวะ", it: "Parco di Futakotamagawa",
        vi: "Công viên Futakotamagawa", id: "Taman Futakotamagawa"
    )

    static let coffeeReading = Self(
        ja: "ベンチでコーヒーを飲みながら読書。", en: "Coffee and reading in the afternoon breeze.", ko: "벤치에서 커피를 마시며 독서.",
        zhHans: "在长椅上喝着咖啡看书。", zhHant: "在長椅上喝著咖啡看書。", de: "Mit Kaffee und Buch auf einer Parkbank gesessen.",
        fr: "Un café et un bon livre sur un banc du parc.", es: "Un café y un libro en un banco del parque.",
        ptBR: "Li um pouco no banco do parque tomando café.", th: "นั่งจิบกาแฟอ่านหนังสือบนม้านั่งในสวน",
        it: "Un caffè e un libro su una panchina del parco.", vi: "Ngồi ghế đá đọc sách và uống cà phê.",
        id: "Duduk di bangku taman sambil membaca dan minum kopi."
    )

    static let bambooGrove = Self(
        ja: "鎌倉の竹林庭園", en: "Kamakura Bamboo Grove", ko: "가마쿠라 대나무 정원", zhHans: "镰仓竹林庭园", zhHant: "鎌倉竹林庭園",
        de: "Bambushain in Kamakura", fr: "Bambouseraie de Kamakura", es: "Bosque de bambú de Kamakura",
        ptBR: "Bosque de bambu de Kamakura", th: "สวนไผ่คามาคุระ", it: "Bosco di bambù di Kamakura",
        vi: "Rừng tre Kamakura", id: "Hutan bambu Kamakura"
    )

    static let bambooStroll = Self(
        ja: "静かな竹林の小径を歩いて落ち着いた。", en: "Quiet stroll through the bamboo grove.", ko: "조용한 대나무 숲길을 걸으며 휴식했다.",
        zhHans: "漫步在安静的竹林小径中。", zhHant: "漫步在安靜的竹林小徑中。", de: "Zwischen den Bambushalmen war es ganz still.",
        fr: "Une balade au calme entre les bambous.", es: "Un paseo tranquilo entre el bambú.",
        ptBR: "Fiz uma caminhada tranquila entre os bambus.", th: "เดินเล่นตามทางเล็ก ๆ ในสวนไผ่ เงียบสงบดี",
        it: "Una passeggiata tranquilla tra i bambù.", vi: "Thong thả tản bộ qua rừng tre yên tĩnh.",
        id: "Berjalan santai di tengah rumpun bambu yang sunyi."
    )

    static let odaibaSeaside = Self(
        ja: "お台場海浜公園", en: "Odaiba Seaside", ko: "오다이바 해변공원", zhHans: "台场海滨公园", zhHant: "台場海濱公園",
        de: "Uferpark in Odaiba", fr: "Parc du littoral d’Odaiba", es: "Parque costero de Odaiba",
        ptBR: "Parque à beira-mar de Odaiba", th: "สวนริมทะเลโอไดบะ", it: "Parco sul mare di Odaiba",
        vi: "Công viên ven biển Odaiba", id: "Taman pesisir Odaiba"
    )

    static let seasideWalk = Self(
        ja: "海沿いを散歩。見晴らしが爽快だった。", en: "Breezy waterfront walk.", ko: "바닷가를 따라 상쾌하게 산책했다.",
        zhHans: "沿着海边散步，视野开阔。", zhHant: "沿著海邊散步，視野開闊。", de: "Die Brise am Wasser war herrlich erfrischend.",
        fr: "Un bon bol d’air en longeant la mer.", es: "Qué bien sienta caminar con la brisa del mar.",
        ptBR: "A brisa do mar deixou a caminhada ainda melhor.", th: "เดินรับลมริมทะเล วิวเปิดโล่งสบายตา",
        it: "Che bella brezza durante la passeggiata sul mare.", vi: "Đi dạo ven biển, gió thổi mát rượi.",
        id: "Segarnya angin laut saat menyusuri pantai."
    )

    static let aoyamaFlorist = Self(
        ja: "青山フラワーショップ", en: "Aoyama Florist", ko: "아오야마 플라워샵", zhHans: "青山花店", zhHant: "青山花店",
        de: "Blumenladen in Aoyama", fr: "Fleuriste d’Aoyama", es: "Floristería de Aoyama",
        ptBR: "Floricultura em Aoyama", th: "ร้านดอกไม้อาโอยามะ", it: "Fioraio di Aoyama", vi: "Tiệm hoa Aoyama",
        id: "Toko bunga Aoyama"
    )

    static let aoyamaTokyo = Self(
        ja: "東京都港区", en: "Aoyama, Tokyo", ko: "도쿄 아오야마", zhHans: "东京青山", zhHant: "東京青山", de: "Aoyama, Tokio",
        fr: "Aoyama, Tokyo", es: "Aoyama, Tokio", ptBR: "Aoyama, Tóquio", th: "อาโอยามะ โตเกียว",
        it: "Aoyama, Tokyo", vi: "Aoyama, Tokyo", id: "Aoyama, Tokyo"
    )

    static let deskFlowers = Self(
        ja: "部屋用の小さなブーケを購入。", en: "Picked up fresh flowers for my desk.", ko: "방에 둘 작은 꽃다발을 샀다.",
        zhHans: "买了一束鲜花装点房间。", zhHant: "買了一束鮮花裝點房間。", de: "Ein kleiner Strauß für meinen Schreibtisch.",
        fr: "Un petit bouquet pour égayer mon bureau.", es: "Un ramo pequeño para alegrar el escritorio.",
        ptBR: "Comprei um buquê pequeno para a minha mesa.", th: "ซื้อช่อดอกไม้เล็ก ๆ มาวางบนโต๊ะ",
        it: "Un piccolo mazzo di fiori per la scrivania.", vi: "Mua một bó hoa nhỏ đặt trên bàn làm việc.",
        id: "Kupilih seikat bunga kecil untuk meja kerjaku."
    )

    static let nezuGarden = Self(
        ja: "根津の日本庭園", en: "Nezu Garden", ko: "네즈 일본 정원", zhHans: "根津日式庭园", zhHant: "根津日式庭園",
        de: "Garten in Nezu", fr: "Jardin de Nezu", es: "Jardín de Nezu", ptBR: "Jardim de Nezu", th: "สวนเนซุ",
        it: "Giardino di Nezu", vi: "Vườn Nezu", id: "Kebun Nezu"
    )

    static let bunkyoTokyo = Self(
        ja: "東京都文京区", en: "Bunkyo, Tokyo", ko: "도쿄 분쿄", zhHans: "东京文京", zhHant: "東京文京", de: "Bunkyō, Tokio",
        fr: "Bunkyō, Tokyo", es: "Bunkyō, Tokio", ptBR: "Bunkyō, Tóquio", th: "บุนเคียว โตเกียว",
        it: "Bunkyō, Tokyo", vi: "Bunkyō, Tokyo", id: "Bunkyo, Tokyo"
    )

    static let mossGarden = Self(
        ja: "苔庭が美しくて穏やかな時間だった。", en: "Peaceful afternoon in the moss garden.", ko: "고즈넉한 정원에서 여유로운 시간을 보냈다.",
        zhHans: "宁静的苔藓庭园让人心情平静。", zhHant: "寧靜的苔蘚庭園讓人心情平靜。", de: "Im grünen Moosgarten kam ich richtig zur Ruhe.",
        fr: "Un moment de calme au milieu du jardin de mousses.", es: "Un rato de calma en el jardín de musgo.",
        ptBR: "Passei a tarde no sossego do jardim de musgos.", th: "ใช้เวลาช่วงบ่ายเงียบ ๆ ในสวนมอส",
        it: "Un momento di pace nel giardino di muschio.", vi: "Một buổi chiều bình yên trong khu vườn phủ rêu.",
        id: "Sore yang damai di taman berlumut."
    )

    static let roppongiDeck = Self(
        ja: "六本木展望デッキ", en: "Roppongi Sky Deck", ko: "롯폰기 전망대", zhHans: "六本木展望台", zhHant: "六本木展望台",
        de: "Aussichtsdeck in Roppongi", fr: "Belvédère de Roppongi", es: "Mirador de Roppongi",
        ptBR: "Mirante de Roppongi", th: "จุดชมวิวรปปงงิ", it: "Belvedere di Roppongi",
        vi: "Đài quan sát Roppongi", id: "Anjungan pandang Roppongi"
    )

    static let roppongiTokyo = Self(
        ja: "東京都港区", en: "Roppongi, Tokyo", ko: "도쿄 롯폰기", zhHans: "东京六本木", zhHant: "東京六本木",
        de: "Roppongi, Tokio", fr: "Roppongi, Tokyo", es: "Roppongi, Tokio", ptBR: "Roppongi, Tóquio",
        th: "รปปงงิ โตเกียว", it: "Roppongi, Tokyo", vi: "Roppongi, Tokyo", id: "Roppongi, Tokyo"
    )

    static let twilightSkyline = Self(
        ja: "夜景と東京タワーの灯りがきれいだった。", en: "City skyline glowing at twilight.", ko: "노을에서 야경으로 바뀌는 순간이 아름다웠다.",
        zhHans: "黄昏到夜景的过渡非常惊艳。", zhHant: "黃昏到夜景的過渡非常驚豔。", de: "In der Dämmerung gingen überall die Lichter an.",
        fr: "À la tombée du jour, la ville s’est illuminée.",
        es: "Al anochecer se han encendido las luces de la ciudad.",
        ptBR: "As luzes da cidade se acenderam no fim da tarde.", th: "พอพลบค่ำ ไฟในเมืองก็ค่อย ๆ สว่างขึ้น",
        it: "Al crepuscolo si sono accese le luci della città.",
        vi: "Thành phố lên đèn khi hoàng hôn buông xuống.", id: "Lampu kota mulai menyala saat senja."
    )

    static let kagurazakaAlley = Self(
        ja: "神楽坂の小径", en: "Kagurazaka Alley", ko: "카구라자카 골목", zhHans: "神乐坂小巷", zhHant: "神樂坂小巷",
        de: "Gassen von Kagurazaka", fr: "Ruelles de Kagurazaka", es: "Callejones de Kagurazaka",
        ptBR: "Vielas de Kagurazaka", th: "ตรอกคางูระซากะ", it: "Vicoli di Kagurazaka", vi: "Ngõ nhỏ Kagurazaka",
        id: "Gang Kagurazaka"
    )

    static let rainyAlley = Self(
        ja: "雨上がりの石畳と緑がきれいだった。", en: "Quiet stone alleys after the rain.", ko: "비 갠 뒤 돌담길 산책이 좋았다.",
        zhHans: "雨后的石板路和绿意很舒服。", zhHant: "雨後的石板路和綠意很舒服。", de: "Nach dem Regen glänzte das Kopfsteinpflaster.",
        fr: "Après la pluie, les pavés brillaient dans la ruelle.",
        es: "Los adoquines brillaban después de la lluvia.",
        ptBR: "As pedras da viela brilhavam depois da chuva.", th: "พื้นหินในตรอกเป็นเงาสวยหลังฝนตก",
        it: "Dopo la pioggia il selciato luccicava.", vi: "Những phiến đá trong ngõ bóng lên sau mưa.",
        id: "Jalan berbatu berkilau sehabis hujan."
    )

    static let inokashiraPark = Self(
        ja: "井の頭公園", en: "Inokashira Park", ko: "이노카시라 공원", zhHans: "井之头公园", zhHant: "井之頭公園",
        de: "Inokashira-Park", fr: "Parc d’Inokashira", es: "Parque de Inokashira", ptBR: "Parque Inokashira",
        th: "สวนอิโนกาชิระ", it: "Parco di Inokashira", vi: "Công viên Inokashira", id: "Taman Inokashira"
    )

    static let musashino = Self(
        ja: "東京都武蔵野市", en: "Musashino", ko: "무사시노", zhHans: "武藏野", zhHant: "武藏野", de: "Musashino",
        fr: "Musashino", es: "Musashino", ptBR: "Musashino", th: "มูซาชิโนะ", it: "Musashino", vi: "Musashino",
        id: "Musashino"
    )

    static let pondPhotos = Self(
        ja: "季節の花を見ながらカメラ散歩。", en: "Photo walk around the pond.", ko: "계절 꽃을 보며 카메라 산책을 즐겼다.",
        zhHans: "带着相机赏花散步。", zhHant: "帶著相機賞花散步。", de: "Mit der Kamera eine Runde um den Teich gedreht.",
        fr: "Un tour de l’étang avec mon appareil photo.", es: "He rodeado el estanque con la cámara en mano.",
        ptBR: "Dei uma volta na lagoa com a câmera na mão.", th: "ถือกล้องเดินถ่ายรูปรอบสระน้ำ",
        it: "Un giro intorno allo stagno con la macchina fotografica.",
        vi: "Cầm máy ảnh đi dạo một vòng quanh hồ.", id: "Berkeliling kolam sambil memotret."
    )

    static let hiddenCafe = Self(
        ja: "代官山の隠れ家カフェ", en: "Daikanyama Cafe", ko: "다이칸야마 카페", zhHans: "代官山隐秘咖啡馆", zhHant: "代官山靜謐咖啡廳",
        de: "Kleines Café in Daikanyama", fr: "Petit café de Daikanyama", es: "Cafecito en Daikanyama",
        ptBR: "Café escondido em Daikanyama", th: "คาเฟ่ลับในไดคันยามะ", it: "Caffè nascosto a Daikanyama",
        vi: "Quán nhỏ ở Daikanyama", id: "Kedai kecil di Daikanyama"
    )

    static let daikanyamaTokyo = Self(
        ja: "東京都渋谷区", en: "Daikanyama, Tokyo", ko: "도쿄 다이칸야마", zhHans: "东京代官山", zhHant: "東京代官山",
        de: "Daikanyama, Tokio", fr: "Daikanyama, Tokyo", es: "Daikanyama, Tokio", ptBR: "Daikanyama, Tóquio",
        th: "ไดคันยามะ โตเกียว", it: "Daikanyama, Tokyo", vi: "Daikanyama, Tokyo", id: "Daikanyama, Tokyo"
    )

    static let balancedDay = Self(
        ja: "朝のランニングから仕事、夜のカフェまで充実した一日。やりたいことが全部片付いて気分がいい！ #充実 #穏やか",
        en: "Great balance today—morning run, focused work, and an evening coffee. Checked off everything on my list! #productive #calm",
        ko: "아침 러닝부터 업무, 저녁 카페까지 알찬 하루. 계획한 일을 모두 끝내서 기분이 좋다! #알찬하루 #여유",
        zhHans: "从晨跑、工作到晚上的咖啡馆，充实又顺心的一天。清单上的事情全都完成了！ #充实 #好心情",
        zhHant: "從晨跑、工作到晚上的咖啡廳，充實又順心的一天。清單上的事情全都完成了！ #充實 #好心情",
        de: "Morgens laufen, konzentriert arbeiten und abends noch ins Café. Heute hat alles gepasst! #ausgeglichen",
        fr: "Footing le matin, travail au calme et café en fin de journée. J’ai fait tout ce que j’avais prévu ! #sérénité",
        es: "Carrera por la mañana, trabajo sin prisas y un café al atardecer. ¡He cumplido todos mis planes! #calma",
        ptBR: "Corrida de manhã, trabalho em dia e um café no fim da tarde. Consegui fazer tudo o que queria! #tranquilidade",
        th: "วิ่งตอนเช้า ทำงานเสร็จตามแผน แล้วแวะคาเฟ่ตอนเย็น วันนี้ได้ทำครบทุกอย่างเลย #สบายใจ",
        it: "Corsa al mattino, lavoro senza distrazioni e un caffè la sera. Oggi ho fatto tutto quello che volevo! #serenità",
        vi: "Sáng chạy bộ, làm việc tập trung, tối ghé quán cà phê. Hôm nay làm được hết những việc đã định! #bìnhyên",
        id: "Pagi lari, siang fokus bekerja, sore mampir minum kopi. Semua rencana hari ini terlaksana! #tenang"
    )

    static let steadyDay = Self(
        ja: "穏やかな一日。少しずつ習慣が身についてきた。", en: "Calm and steady day. Habits are sticking.",
        ko: "차분한 하루. 조금씩 습관이 자리 잡고 있다.", zhHans: "平静的一天，好习惯慢慢养成了。", zhHant: "平靜的一天，好習慣慢慢養成了。",
        de: "Ein ruhiger Tag. Meine neuen Gewohnheiten fallen mir langsam leichter.",
        fr: "Journée tranquille. Mes nouvelles habitudes s’installent peu à peu.",
        es: "Un día tranquilo. Poco a poco voy cogiendo el hábito.",
        ptBR: "Um dia tranquilo. Aos poucos, os novos hábitos viram rotina.",
        th: "วันนี้สบาย ๆ เริ่มชินกับกิจวัตรใหม่ทีละนิด",
        it: "Giornata tranquilla. Le nuove abitudini iniziano a venirmi naturali.",
        vi: "Một ngày nhẹ nhàng. Những thói quen mới dần vào nếp.",
        id: "Hari yang tenang. Kebiasaan baruku mulai terasa alami."
    )

    // MARK: - Travel map

    static let seongsuCafes = Self(
        ja: "聖水カフェ通り", en: "Seongsu Cafe St.", ko: "성수동 카페거리", zhHans: "圣水洞咖啡街", zhHant: "聖水洞咖啡街",
        de: "Cafés in Seongsu", fr: "Rue des cafés de Seongsu", es: "Calle de los cafés de Seongsu",
        ptBR: "Rua dos cafés de Seongsu", th: "ถนนคาเฟ่ย่านซองซู", it: "Via dei caffè di Seongsu",
        vi: "Phố cà phê Seongsu", id: "Deretan kedai kopi Seongsu"
    )

    static let seoul = Self(
        ja: "韓国 ソウル", en: "Seoul, Korea", ko: "서울 성동구", zhHans: "韩国 首尔", zhHant: "韓國 首爾", de: "Seoul, Südkorea",
        fr: "Séoul, Corée du Sud", es: "Seúl, Corea del Sur", ptBR: "Seul, Coreia do Sul", th: "โซล เกาหลีใต้",
        it: "Seul, Corea del Sud", vi: "Seoul, Hàn Quốc", id: "Seoul, Korea Selatan"
    )

    static let seoulWeekend = Self(
        ja: "ソウル週末旅。", en: "Weekend trip in Seoul.", ko: "성수동 카페 투어.", zhHans: "首尔周末旅行。", zhHant: "首爾週末旅行。",
        de: "Ein Wochenende in Seoul.", fr: "Un week-end à Séoul.", es: "Fin de semana en Seúl.",
        ptBR: "Fim de semana em Seul.", th: "มาเที่ยวโซลช่วงสุดสัปดาห์", it: "Un fine settimana a Seul.",
        vi: "Cuối tuần đi chơi ở Seoul.", id: "Akhir pekan di Seoul."
    )

    static let haeundaeBeach = Self(
        ja: "海雲台ビーチ", en: "Haeundae Beach", ko: "해운대 해변", zhHans: "海云台海滩", zhHant: "海雲台海灘",
        de: "Strand von Haeundae", fr: "Plage de Haeundae", es: "Playa de Haeundae", ptBR: "Praia de Haeundae",
        th: "หาดแฮอุนแด", it: "Spiaggia di Haeundae", vi: "Bãi biển Haeundae", id: "Pantai Haeundae"
    )

    static let busan = Self(
        ja: "韓国 釜山", en: "Busan, Korea", ko: "부산 해운대", zhHans: "韩国 釜山", zhHant: "韓國 釜山", de: "Busan, Südkorea",
        fr: "Busan, Corée du Sud", es: "Busan, Corea del Sur", ptBR: "Busan, Coreia do Sul",
        th: "ปูซาน เกาหลีใต้", it: "Busan, Corea del Sud", vi: "Busan, Hàn Quốc", id: "Busan, Korea Selatan"
    )

    static let busanWalk = Self(
        ja: "海沿いの散歩道。", en: "Ocean walk in Busan.", ko: "바다 산책.", zhHans: "海边漫步。", zhHant: "海邊漫步。",
        de: "Am Strand von Busan spazieren gegangen.", fr: "Une promenade en bord de mer à Busan.",
        es: "Paseo junto al mar en Busan.", ptBR: "Caminhada à beira-mar em Busan.",
        th: "เดินเล่นริมทะเลที่ปูซาน", it: "Passeggiata sul mare a Busan.", vi: "Dạo biển ở Busan.",
        id: "Jalan-jalan di tepi laut Busan."
    )

    static let jiufenStreet = Self(
        ja: "九份老街", en: "Jiufen Old St.", ko: "지우펀 옛거리", zhHans: "九份老街", zhHant: "九份老街",
        de: "Altstadt von Jiufen", fr: "Vieille rue de Jiufen", es: "Calle antigua de Jiufen",
        ptBR: "Rua antiga de Jiufen", th: "ถนนโบราณจิ่วเฟิ่น", it: "Via antica di Jiufen", vi: "Phố cổ Cửu Phần",
        id: "Jalan tua Jiufen"
    )

    static let newTaipei = Self(
        ja: "台湾 新北市", en: "Taipei, Taiwan", ko: "대만 타이베이", zhHans: "台湾 新北", zhHant: "台灣 新北",
        de: "Neu-Taipeh, Taiwan", fr: "Nouveau Taipei, Taïwan", es: "Nueva Taipéi, Taiwán",
        ptBR: "Nova Taipé, Taiwan", th: "นิวไทเป ไต้หวัน", it: "Nuova Taipei, Taiwan", vi: "Tân Bắc, Đài Loan",
        id: "Taipei Baru, Taiwan"
    )

    static let lanterns = Self(
        ja: "夕暮れの提灯。", en: "Lanterns at dusk.", ko: "노을 진 골목.", zhHans: "黄昏灯笼街。", zhHant: "黃昏燈籠街。",
        de: "Bei Einbruch der Dunkelheit leuchteten die Laternen.",
        fr: "Les lanternes se sont allumées à la tombée du jour.",
        es: "Los farolillos se encendieron al anochecer.", ptBR: "As lanternas se acenderam ao anoitecer.",
        th: "โคมไฟเริ่มสว่างตอนพลบค่ำ", it: "Le lanterne si sono accese all’imbrunire.",
        vi: "Đèn lồng sáng lên lúc chạng vạng.", id: "Lampion mulai menyala saat senja."
    )

    static let yongkangStreet = Self(
        ja: "永康街", en: "Yongkang St.", ko: "융캉제", zhHans: "永康街", zhHant: "永康街", de: "Yongkang-Straße",
        fr: "Rue Yongkang", es: "Calle Yongkang", ptBR: "Rua Yongkang", th: "ถนนหย่งคัง", it: "Via Yongkang",
        vi: "Phố Vĩnh Khang", id: "Jalan Yongkang"
    )

    static let taipei = Self(
        ja: "台湾 台北市", en: "Taipei, Taiwan", ko: "대만 타이베이", zhHans: "台湾 台北", zhHant: "台灣 台北",
        de: "Taipeh, Taiwan", fr: "Taipei, Taïwan", es: "Taipéi, Taiwán", ptBR: "Taipé, Taiwan",
        th: "ไทเป ไต้หวัน", it: "Taipei, Taiwan", vi: "Đài Bắc, Đài Loan", id: "Taipei, Taiwan"
    )

    static let mangoIce = Self(
        ja: "小籠包とマンゴー。", en: "Dim sum & mango ice.", ko: "맛집 탐방.", zhHans: "小笼包和芒果冰。", zhHant: "小籠包和芒果冰。",
        de: "Nach den Teigtaschen gab es Mangoeis.",
        fr: "Des raviolis vapeur, puis un dessert glacé à la mangue.",
        es: "Empanadillas al vapor y helado de mango.", ptBR: "Bolinhos no vapor e sorvete de manga.",
        th: "กินเสี่ยวหลงเปาแล้วต่อด้วยน้ำแข็งไสมะม่วง", it: "Ravioli al vapore e gelato al mango.",
        vi: "Ăn bánh bao hấp rồi gọi thêm đá bào xoài.", id: "Pangsit kukus dan es serut mangga."
    )

    static let victoriaPeak = Self(
        ja: "ビクトリア・ピーク", en: "Victoria Peak", ko: "빅토리아 피크", zhHans: "太平山顶", zhHant: "太平山頂",
        de: "Victoria-Gipfel", fr: "Pic Victoria", es: "Pico Victoria", ptBR: "Pico Vitória",
        th: "ยอดเขาวิกตอเรีย", it: "Picco Vittoria", vi: "Đỉnh Victoria", id: "Puncak Victoria"
    )

    static let hongKong = Self(
        ja: "香港", en: "Hong Kong", ko: "홍콩", zhHans: "香港", zhHant: "香港", de: "Hongkong", fr: "Hong Kong",
        es: "Hong Kong", ptBR: "Hong Kong", th: "ฮ่องกง", it: "Hong Kong", vi: "Hồng Kông", id: "Hong Kong"
    )

    static let nightView = Self(
        ja: "百万ドルの夜景。", en: "Night skyline view.", ko: "화려한 야경.", zhHans: "维港夜景。", zhHant: "維港夜景。",
        de: "Von oben funkelte die ganze Stadt.", fr: "D’en haut, toute la ville scintillait.",
        es: "Desde la cima se veía toda la ciudad iluminada.",
        ptBR: "Lá do alto dava para ver a cidade toda iluminada.", th: "มองจากยอดเขาเห็นแสงไฟทั่วทั้งเมือง",
        it: "Dall’alto brillavano tutte le luci della città.", vi: "Từ trên cao nhìn thành phố sáng rực.",
        id: "Dari atas, seluruh kota terlihat berkilau."
    )

    static let watArun = Self(
        ja: "ワット・アルン", en: "Wat Arun", ko: "왓 아룬", zhHans: "郑王庙", zhHant: "鄭王廟", de: "Tempel Wat Arun",
        fr: "Temple de Wat Arun", es: "Templo de Wat Arun", ptBR: "Templo Wat Arun", th: "วัดอรุณ",
        it: "Tempio Wat Arun", vi: "Chùa Wat Arun", id: "Kuil Wat Arun"
    )

    static let bangkok = Self(
        ja: "タイ バンコク", en: "Bangkok, Thailand", ko: "태국 방콕", zhHans: "泰国 曼谷", zhHant: "泰國 曼谷",
        de: "Bangkok, Thailand", fr: "Bangkok, Thaïlande", es: "Bangkok, Tailandia", ptBR: "Bangcoc, Tailândia",
        th: "กรุงเทพฯ ประเทศไทย", it: "Bangkok, Thailandia", vi: "Bangkok, Thái Lan", id: "Bangkok, Thailand"
    )

    static let riversideSunset = Self(
        ja: "川沿いの夕焼け。", en: "Riverside sunset.", ko: "강변 노을.", zhHans: "湄南河日落。", zhHant: "湄南河日落。",
        de: "Sonnenuntergang am Flussufer.", fr: "Coucher de soleil au bord du fleuve.",
        es: "Atardecer junto al río.", ptBR: "Pôr do sol à beira do rio.", th: "นั่งดูพระอาทิตย์ตกริมแม่น้ำ",
        it: "Tramonto in riva al fiume.", vi: "Ngắm hoàng hôn bên sông.", id: "Menikmati senja di tepi sungai."
    )

    static let marinaBay = Self(
        ja: "マリーナベイ", en: "Marina Bay", ko: "마리나 베이", zhHans: "滨海湾", zhHant: "濱海灣", de: "Ufer von Marina Bay",
        fr: "Baie de Marina", es: "Bahía de Marina", ptBR: "Baía da Marina", th: "อ่าวมารีนา",
        it: "Baia di Marina", vi: "Vịnh Marina", id: "Teluk Marina"
    )

    static let singapore = Self(
        ja: "シンガポール", en: "Singapore", ko: "싱가포르", zhHans: "新加坡", zhHant: "新加坡", de: "Singapur", fr: "Singapour",
        es: "Singapur", ptBR: "Singapura", th: "สิงคโปร์", it: "Singapore", vi: "Singapore", id: "Singapura"
    )

    static let bayfrontWalk = Self(
        ja: "海風と建築。", en: "Bayfront walk.", ko: "바닷바람 산책.", zhHans: "海湾漫步。", zhHant: "海灣漫步。",
        de: "Eine Runde am Wasser gedreht.", fr: "Une balade le long de la baie.", es: "Paseo por la bahía.",
        ptBR: "Caminhada pela orla da baía.", th: "เดินเล่นรับลมรอบอ่าว", it: "Passeggiata lungo la baia.",
        vi: "Đi bộ dọc bờ vịnh.", id: "Jalan santai di tepi teluk."
    )

    static let tumonBeach = Self(
        ja: "タモンビーチ", en: "Tumon Beach", ko: "투몬 비치", zhHans: "杜梦湾", zhHant: "杜夢灣", de: "Strand von Tumon",
        fr: "Plage de Tumon", es: "Playa de Tumon", ptBR: "Praia de Tumon", th: "หาดทูมอน",
        it: "Spiaggia di Tumon", vi: "Bãi biển Tumon", id: "Pantai Tumon"
    )

    static let guam = Self(
        ja: "グアム", en: "Guam", ko: "괌", zhHans: "关岛", zhHant: "關島", de: "Guam", fr: "Guam", es: "Guam",
        ptBR: "Guam", th: "กวม", it: "Guam", vi: "Guam", id: "Guam"
    )

    static let clearSea = Self(
        ja: "透き通る海。", en: "Crystal clear water.", ko: "투명한 바다.", zhHans: "清澈大海。", zhHant: "清澈大海。",
        de: "Das Wasser war glasklar.", fr: "L’eau était limpide.", es: "El agua estaba cristalina.",
        ptBR: "A água estava cristalina.", th: "น้ำทะเลใสจนมองเห็นพื้น", it: "L’acqua era limpidissima.",
        vi: "Nước biển trong vắt.", id: "Air lautnya jernih sekali."
    )

    static let sydneyHarbour = Self(
        ja: "シドニー・ハーバー", en: "Sydney Harbour", ko: "시드니 하버", zhHans: "悉尼港", zhHant: "雪梨港",
        de: "Hafen von Sydney", fr: "Port de Sydney", es: "Puerto de Sídney", ptBR: "Porto de Sydney",
        th: "อ่าวซิดนีย์", it: "Porto di Sydney", vi: "Cảng Sydney", id: "Pelabuhan Sydney"
    )

    static let sydney = Self(
        ja: "オーストラリア", en: "Sydney, Australia", ko: "호주 시드니", zhHans: "澳大利亚 悉尼", zhHant: "澳洲 雪梨",
        de: "Sydney, Australien", fr: "Sydney, Australie", es: "Sídney, Australia", ptBR: "Sydney, Austrália",
        th: "ซิดนีย์ ออสเตรเลีย", it: "Sydney, Australia", vi: "Sydney, Úc", id: "Sydney, Australia"
    )

    static let harbourSky = Self(
        ja: "港の青空。", en: "Sunny harbour view.", ko: "시원한 항구 풍경.", zhHans: "阳光海港。", zhHant: "陽光海港。",
        de: "Strahlend blauer Himmel über dem Hafen.", fr: "Un grand ciel bleu au-dessus du port.",
        es: "Cielo azul sobre el puerto.", ptBR: "Céu azul sobre o porto.", th: "ท้องฟ้าสีครามเหนืออ่าว",
        it: "Cielo azzurro sopra il porto.", vi: "Bầu trời xanh trong trên bến cảng.",
        id: "Langit biru membentang di atas pelabuhan."
    )

    static let arashiyama = Self(
        ja: "嵐山の竹林", en: "Arashiyama", ko: "아라시야마 대나무숲", zhHans: "岚山竹林", zhHant: "嵐山竹林",
        de: "Bambuswald in Arashiyama", fr: "Bambouseraie d’Arashiyama", es: "Bosque de bambú de Arashiyama",
        ptBR: "Bosque de bambu de Arashiyama", th: "ป่าไผ่อาราชิยามะ", it: "Bosco di bambù di Arashiyama",
        vi: "Rừng tre Arashiyama", id: "Hutan bambu Arashiyama"
    )

    static let kyoto = Self(
        ja: "京都府京都市", en: "Kyoto, Japan", ko: "일본 교토", zhHans: "日本 京都", zhHant: "日本 京都", de: "Kyoto, Japan",
        fr: "Kyoto, Japon", es: "Kioto, Japón", ptBR: "Quioto, Japão", th: "เกียวโต ญี่ปุ่น",
        it: "Kyoto, Giappone", vi: "Kyoto, Nhật Bản", id: "Kyoto, Jepang"
    )

    static let earlyStroll = Self(
        ja: "早朝の竹林。", en: "Early morning stroll.", ko: "이른 아침 산책.", zhHans: "清晨竹林。", zhHant: "清晨竹林。",
        de: "Frühmorgens war der Bambuswald ganz still.", fr: "Tôt le matin, la bambouseraie était déserte.",
        es: "Un paseo de madrugada entre el bambú.", ptBR: "Passeio entre os bambus logo cedo.",
        th: "เดินเล่นในป่าไผ่ตั้งแต่เช้าตรู่", it: "Passeggiata di prima mattina tra i bambù.",
        vi: "Đi giữa rừng tre lúc sáng sớm.", id: "Jalan pagi di antara rumpun bambu."
    )

    static let odoriPark = Self(
        ja: "大通公園", en: "Odori Park", ko: "오도리 공원", zhHans: "大通公园", zhHant: "大通公園", de: "Ōdōri-Park",
        fr: "Parc Ōdōri", es: "Parque Ōdōri", ptBR: "Parque Odori", th: "สวนโอโดริ", it: "Parco Ōdōri",
        vi: "Công viên Odori", id: "Taman Odori"
    )

    static let sapporo = Self(
        ja: "北海道札幌市", en: "Sapporo, Japan", ko: "일본 삿포로", zhHans: "日本 札幌", zhHant: "日本 札幌", de: "Sapporo, Japan",
        fr: "Sapporo, Japon", es: "Sapporo, Japón", ptBR: "Sapporo, Japão", th: "ซัปโปโร ญี่ปุ่น",
        it: "Sapporo, Giappone", vi: "Sapporo, Nhật Bản", id: "Sapporo, Jepang"
    )

    static let hokkaidoTrip = Self(
        ja: "北海道旅。", en: "Hokkaido trip.", ko: "홋카이도 여행.", zhHans: "北海道之旅。", zhHant: "北海道之旅。",
        de: "Unterwegs auf Hokkaido.", fr: "Quelques jours à Hokkaidō.", es: "De viaje por Hokkaidō.",
        ptBR: "Viajando por Hokkaido.", th: "ทริปเที่ยวฮอกไกโด", it: "In viaggio a Hokkaidō.",
        vi: "Một chuyến đi Hokkaido.", id: "Jalan-jalan di Hokkaido."
    )

    static let kouriIsland = Self(
        ja: "古宇利島ビーチ", en: "Kouri Island", ko: "고우리 섬", zhHans: "古宇利岛", zhHant: "古宇利島", de: "Insel Kōri",
        fr: "Île de Kōri", es: "Isla de Kōri", ptBR: "Ilha de Kouri", th: "เกาะโคริ", it: "Isola di Kōri",
        vi: "Đảo Kouri", id: "Pulau Kouri"
    )

    static let okinawa = Self(
        ja: "沖縄県", en: "Okinawa, Japan", ko: "일본 오키나와", zhHans: "日本 冲绳", zhHant: "日本 沖繩", de: "Okinawa, Japan",
        fr: "Okinawa, Japon", es: "Okinawa, Japón", ptBR: "Okinawa, Japão", th: "โอกินาวะ ญี่ปุ่น",
        it: "Okinawa, Giappone", vi: "Okinawa, Nhật Bản", id: "Okinawa, Jepang"
    )

    static let emeraldDrive = Self(
        ja: "エメラルドの海。", en: "Emerald ocean drive.", ko: "에메랄드빛 바다.", zhHans: "翡翠海滩。", zhHant: "翡翠海灘。",
        de: "An der smaragdgrünen Küste entlanggefahren.", fr: "Une virée le long d’une mer émeraude.",
        es: "Ruta en coche junto al mar de color esmeralda.",
        ptBR: "Passeio de carro à beira do mar verde-esmeralda.", th: "ขับรถเลียบทะเลสีเขียวมรกต",
        it: "In auto lungo un mare color smeraldo.", vi: "Lái xe dọc vùng biển xanh ngọc.",
        id: "Berkendara menyusuri laut hijau zamrud."
    )

    // MARK: - Calendar and tasks

    static let teamStandup = Self(
        ja: "チーム朝会", en: "Team Standup", ko: "팀 아침 회의", zhHans: "团队晨会", zhHant: "團隊晨會", de: "Morgenrunde",
        fr: "Point d’équipe", es: "Reunión de equipo", ptBR: "Reunião da equipe", th: "ประชุมทีมตอนเช้า",
        it: "Riunione di squadra", vi: "Họp nhóm buổi sáng", id: "Rapat tim pagi"
    )

    static let cafeLunch = Self(
        ja: "代官山カフェでランチ", en: "Cafe Lunch", ko: "카페 런치", zhHans: "咖啡馆午餐", zhHant: "咖啡廳午餐",
        de: "Mittagessen im Café", fr: "Déjeuner au café", es: "Comida en la cafetería", ptBR: "Almoço no café",
        th: "มื้อเที่ยงที่คาเฟ่", it: "Pranzo al caffè", vi: "Ăn trưa ở quán", id: "Makan siang di kedai"
    )

    static let designReview = Self(
        ja: "デザインレビュー", en: "Design Review", ko: "디자인 리뷰", zhHans: "设计评审", zhHant: "設計評審",
        de: "Entwurf besprechen", fr: "Relecture des maquettes", es: "Revisar el diseño",
        ptBR: "Revisão do projeto", th: "ทบทวนแบบร่าง", it: "Revisione bozze", vi: "Duyệt thiết kế",
        id: "Tinjauan desain"
    )

    static let eveningRun = Self(
        ja: "ナイトラン 5km", en: "Evening Run 5K", ko: "야간 러닝 5km", zhHans: "夜跑 5公里", zhHant: "夜跑 5公里",
        de: "Abendlauf · 5 km", fr: "Course du soir · 5 km", es: "Carrera de tarde · 5 km",
        ptBR: "Corrida à noite · 5 km", th: "วิ่งเย็น 5 กม.", it: "Corsa serale · 5 km", vi: "Chạy chiều 5 km",
        id: "Lari sore 5 km"
    )

    static let morningWalk = Self(
        ja: "朝の散歩", en: "Morning Walk", ko: "아침 산책", zhHans: "晨间散步", zhHant: "晨間散步", de: "Morgenspaziergang",
        fr: "Balade matinale", es: "Paseo matinal", ptBR: "Caminhada matinal", th: "เดินเล่นตอนเช้า",
        it: "Passeggiata mattutina", vi: "Đi bộ buổi sáng", id: "Jalan pagi"
    )

    static let productMeeting = Self(
        ja: "企画ミーティング", en: "Product Sync", ko: "기획 미팅", zhHans: "策划会议", zhHant: "企劃會議",
        de: "Projektbesprechung", fr: "Réunion produit", es: "Reunión de producto", ptBR: "Reunião de produto",
        th: "ประชุมวางแผนงาน", it: "Riunione di progetto", vi: "Họp dự án", id: "Rapat produk"
    )

    static let lunchWithFriend = Self(
        ja: "友人とランチ", en: "Lunch w/ Alex", ko: "친구와 점심", zhHans: "朋友聚餐", zhHant: "朋友聚餐", de: "Essen mit Alex",
        fr: "Déjeuner avec Alex", es: "Comida con Álex", ptBR: "Almoço com Alex", th: "กินข้าวกับเพื่อน",
        it: "Pranzo con Alex", vi: "Ăn trưa với bạn", id: "Makan bersama teman"
    )

    static let englishClass = Self(
        ja: "英語レッスン", en: "English Class", ko: "영어 수업", zhHans: "英语课", zhHant: "英語課", de: "Englischkurs",
        fr: "Cours d’anglais", es: "Clase de inglés", ptBR: "Aula de inglês", th: "เรียนภาษาอังกฤษ",
        it: "Corso d’inglese", vi: "Lớp tiếng Anh", id: "Kelas bahasa Inggris"
    )

    static let designMeeting = Self(
        ja: "デザイン定例", en: "Design Sync", ko: "디자인 정례", zhHans: "设计例会", zhHant: "設計例會", de: "Entwurfsrunde",
        fr: "Point maquettes", es: "Reunión de diseño", ptBR: "Reunião de criação", th: "ประชุมออกแบบ",
        it: "Riunione creativa", vi: "Họp thiết kế", id: "Rapat desain"
    )

    static let beachWeekend = Self(
        ja: "鎌倉・湘南 小旅行", en: "Beach Weekend", ko: "가마쿠라 여행", zhHans: "海滨周末游", zhHant: "海濱週末遊",
        de: "Wochenende am Meer", fr: "Week-end à la mer", es: "Escapada a la playa",
        ptBR: "Fim de semana na praia", th: "เที่ยวทะเลสุดสัปดาห์", it: "Fine settimana al mare",
        vi: "Cuối tuần đi biển", id: "Akhir pekan di pantai"
    )

    static let gym = Self(
        ja: "ジム", en: "Gym", ko: "헬스장", zhHans: "健身房", zhHant: "健身房", de: "Fitnessstudio", fr: "Salle de sport",
        es: "Gimnasio", ptBR: "Academia", th: "เข้ายิม", it: "Palestra", vi: "Tập ở phòng tập",
        id: "Latihan di sasana"
    )

    static let specReview = Self(
        ja: "仕様確認", en: "Spec Review", ko: "스펙 확인", zhHans: "需求确认", zhHant: "規格確認", de: "Anforderungen prüfen",
        fr: "Relire le cahier des charges", es: "Revisar requisitos", ptBR: "Revisar requisitos",
        th: "ตรวจข้อกำหนด", it: "Verifica requisiti", vi: "Rà soát yêu cầu", id: "Tinjau spesifikasi"
    )

    static let bookClub = Self(
        ja: "読書会", en: "Book Club", ko: "독서 모임", zhHans: "读书会", zhHant: "讀書會", de: "Lesekreis",
        fr: "Club de lecture", es: "Club de lectura", ptBR: "Clube do livro", th: "ชมรมหนังสือ",
        it: "Gruppo di lettura", vi: "Câu lạc bộ sách", id: "Klub buku"
    )

    static let dentist = Self(
        ja: "歯科検診", en: "Dentist", ko: "치과 검진", zhHans: "牙科检查", zhHant: "牙科檢查", de: "Zahnarzttermin",
        fr: "Dentiste", es: "Dentista", ptBR: "Dentista", th: "นัดหมอฟัน", it: "Dentista", vi: "Khám răng",
        id: "Periksa gigi"
    )

    static let museumVisit = Self(
        ja: "美術館めぐり", en: "Art Museum", ko: "미술관 전시", zhHans: "逛美术馆", zhHant: "逛美術館", de: "Museumsbesuch",
        fr: "Visite au musée", es: "Visita al museo", ptBR: "Visita ao museu", th: "ชมพิพิธภัณฑ์",
        it: "Visita al museo", vi: "Thăm bảo tàng", id: "Kunjungan ke museum"
    )

    static let bayExcursion = Self(
        ja: "横浜みなとみらい散策", en: "Bay Day Trip", ko: "요코하마 산책", zhHans: "港湾一日游", zhHant: "港灣一日遊",
        de: "Ausflug zur Bucht", fr: "Sortie dans la baie", es: "Excursión a la bahía",
        ptBR: "Passeio pela baía", th: "เที่ยวอ่าวโยโกฮามะ", it: "Gita alla baia", vi: "Dạo quanh vịnh",
        id: "Wisata teluk"
    )

    static let weeklyRetro = Self(
        ja: "週次ふりかえり", en: "Weekly Retro", ko: "주간 회고", zhHans: "周复盘", zhHant: "週回顧", de: "Wochenrückblick",
        fr: "Bilan de la semaine", es: "Balance semanal", ptBR: "Balanço da semana", th: "สรุปงานประจำสัปดาห์",
        it: "Bilancio settimanale", vi: "Tổng kết tuần", id: "Evaluasi mingguan"
    )

    static let morningFiveKm = Self(
        ja: "朝ラン 5km", en: "Morning 5K", ko: "아침 러닝", zhHans: "晨跑 5km", zhHant: "晨跑 5km",
        de: "Morgenlauf · 5 km", fr: "Course matinale · 5 km", es: "Carrera matinal · 5 km",
        ptBR: "Corrida matinal · 5 km", th: "วิ่งเช้า 5 กม.", it: "Corsa mattutina · 5 km", vi: "Chạy sáng 5 km",
        id: "Lari pagi 5 km"
    )

    static let releasePrep = Self(
        ja: "リリース準備", en: "Release Prep", ko: "출시 준비", zhHans: "发布准备", zhHant: "發佈準備",
        de: "Freigabe vorbereiten", fr: "Préparer le lancement", es: "Preparar el lanzamiento",
        ptBR: "Preparar o lançamento", th: "เตรียมเปิดตัว", it: "Preparare il lancio", vi: "Chuẩn bị ra mắt",
        id: "Persiapan peluncuran"
    )

    static let parkPicnic = Self(
        ja: "公園ピクニック", en: "Park Picnic", ko: "공원 피크닉", zhHans: "公园野餐", zhHant: "公園野餐", de: "Picknick im Park",
        fr: "Pique-nique au parc", es: "Pícnic en el parque", ptBR: "Piquenique no parque", th: "ปิกนิกในสวน",
        it: "Picnic al parco", vi: "Dã ngoại ở công viên", id: "Piknik di taman"
    )

    static let teamDinner = Self(
        ja: "打ち上げディナー", en: "Team Dinner", ko: "회식 저녁", zhHans: "庆功晚餐", zhHant: "慶功晚餐", de: "Abendessen im Team",
        fr: "Dîner d’équipe", es: "Cena de equipo", ptBR: "Jantar da equipe", th: "มื้อเย็นกับทีม",
        it: "Cena di squadra", vi: "Ăn tối cùng nhóm", id: "Makan malam tim"
    )

    static let yoga = Self(
        ja: "ヨガ", en: "Yoga", ko: "요가", zhHans: "瑜伽", zhHant: "瑜伽", de: "Yoga", fr: "Yoga", es: "Yoga",
        ptBR: "Ioga", th: "โยคะ", it: "Yoga", vi: "Tập yoga", id: "Latihan yoga"
    )

    static let hotSprings = Self(
        ja: "箱根・温泉リトリート", en: "Hot Spring Trip", ko: "온천 여행", zhHans: "温泉度假", zhHant: "溫泉度假",
        de: "Ausflug zur Therme", fr: "Séjour aux thermes", es: "Escapada a las termas",
        ptBR: "Viagem às termas", th: "เที่ยวบ่อน้ำพุร้อน", it: "Gita alle terme", vi: "Đi suối nước nóng",
        id: "Wisata air panas"
    )

    static let presentationPrep = Self(
        ja: "プレゼン準備", en: "Deck Prep", ko: "발표 준비", zhHans: "演讲准备", zhHant: "簡報準備", de: "Vortrag vorbereiten",
        fr: "Préparer l’exposé", es: "Preparar la presentación", ptBR: "Preparar apresentação",
        th: "เตรียมนำเสนองาน", it: "Preparare le diapositive", vi: "Soạn bài thuyết trình",
        id: "Siapkan presentasi"
    )

    static let haircut = Self(
        ja: "美容院", en: "Haircut", ko: "미용실", zhHans: "理发", zhHant: "剪髮", de: "Friseurtermin", fr: "Coiffeur",
        es: "Peluquería", ptBR: "Corte de cabelo", th: "ตัดผม", it: "Parrucchiere", vi: "Cắt tóc",
        id: "Potong rambut"
    )

    static let languageStudy = Self(
        ja: "英語シャドーイング", en: "Language Study", ko: "영어 회화", zhHans: "英语口语", zhHant: "英語口說",
        de: "Aussprache üben", fr: "Travailler l’oral", es: "Practicar pronunciación",
        ptBR: "Treino de pronúncia", th: "ฝึกออกเสียง", it: "Esercizi di pronuncia", vi: "Luyện phát âm",
        id: "Latihan pelafalan"
    )

    static let monthlyReview = Self(
        ja: "月次レビュー", en: "Monthly Review", ko: "월간 리뷰", zhHans: "月度复盘", zhHant: "月度回顧", de: "Monatsrückblick",
        fr: "Bilan du mois", es: "Balance mensual", ptBR: "Balanço do mês", th: "ทบทวนประจำเดือน",
        it: "Bilancio del mese", vi: "Tổng kết tháng", id: "Evaluasi bulanan"
    )

    static let kyotoWeekend = Self(
        ja: "京都・秋の週末旅", en: "Kyoto Weekend", ko: "교토 주말 여행", zhHans: "京都周末游", zhHant: "京都週末遊",
        de: "Wochenende in Kyoto", fr: "Week-end à Kyoto", es: "Escapada a Kioto", ptBR: "Passeio em Quioto",
        th: "เที่ยวเกียวโต", it: "Fine settimana a Kyoto", vi: "Cuối tuần ở Kyoto", id: "Akhir pekan di Kyoto"
    )

    static let weeklyMeeting = Self(
        ja: "定例MTG", en: "Weekly Sync", ko: "정기 미팅", zhHans: "周例会", zhHant: "週例會", de: "Wochenbesprechung",
        fr: "Réunion hebdo", es: "Reunión semanal", ptBR: "Reunião semanal", th: "ประชุมประจำสัปดาห์",
        it: "Riunione settimanale", vi: "Họp hằng tuần", id: "Rapat mingguan"
    )

    static let cafeStudy = Self(
        ja: "カフェ作業", en: "Cafe Study", ko: "카페 작업", zhHans: "咖啡馆学习", zhHant: "咖啡廳學習", de: "Lernen im Café",
        fr: "Révisions au café", es: "Estudiar en la cafetería", ptBR: "Estudar no café",
        th: "อ่านหนังสือที่คาเฟ่", it: "Studio al caffè", vi: "Học ở quán cà phê", id: "Belajar di kedai kopi"
    )

    static let dinnerOut = Self(
        ja: "友人とディナー", en: "Dinner Out", ko: "친구와 저녁", zhHans: "朋友晚餐", zhHant: "朋友晚餐", de: "Essen mit Freunden",
        fr: "Dîner entre amis", es: "Cena con amigos", ptBR: "Jantar com amigos", th: "มื้อเย็นกับเพื่อน",
        it: "Cena con amici", vi: "Ăn tối với bạn", id: "Makan malam bersama teman"
    )

    static let mountainTrip = Self(
        ja: "軽井沢 週末旅", en: "Mountain Trip", ko: "주말 여행", zhHans: "周末短途游", zhHant: "週末短途遊",
        de: "Ausflug in die Berge", fr: "Séjour en montagne", es: "Escapada a la montaña",
        ptBR: "Passeio na serra", th: "เที่ยวภูเขา", it: "Gita in montagna", vi: "Đi chơi vùng núi",
        id: "Liburan ke pegunungan"
    )

    static let morningRun = Self(
        ja: "朝ラン 5km", en: "Morning Run", ko: "아침 러닝", zhHans: "晨跑 5km", zhHant: "晨跑 5km", de: "Frühlauf · 5 km",
        fr: "Footing matinal", es: "Correr por la mañana", ptBR: "Corrida de manhã", th: "วิ่งตอนเช้า",
        it: "Corsa del mattino", vi: "Chạy bộ buổi sáng", id: "Lari pagi"
    )

    static let planning = Self(
        ja: "企画会議", en: "Planning", ko: "기획 회의", zhHans: "策划会", zhHant: "企劃會", de: "Planungsrunde",
        fr: "Réunion de préparation", es: "Planificación", ptBR: "Planejamento", th: "ประชุมวางแผน",
        it: "Pianificazione", vi: "Lên kế hoạch", id: "Perencanaan"
    )

    static let englishLesson = Self(
        ja: "英語レッスン", en: "English", ko: "영어 수업", zhHans: "英语课", zhHant: "英語課", de: "Englisch üben",
        fr: "Anglais", es: "Inglés", ptBR: "Inglês", th: "ฝึกภาษาอังกฤษ", it: "Inglese", vi: "Ôn tiếng Anh",
        id: "Belajar bahasa Inggris"
    )

    static let yearEndParty = Self(
        ja: "忘年会", en: "Year-End Party", ko: "송년회", zhHans: "年终聚会", zhHant: "年終聚會", de: "Jahresabschlussfeier",
        fr: "Fête de fin d’année", es: "Fiesta de fin de año", ptBR: "Festa de fim de ano",
        th: "งานเลี้ยงส่งท้ายปี", it: "Festa di fine anno", vi: "Tiệc cuối năm", id: "Pesta akhir tahun"
    )

    static let artExpo = Self(
        ja: "展示会・イベント", en: "Art Expo", ko: "전시회", zhHans: "艺术展", zhHant: "藝術展", de: "Kunstausstellung",
        fr: "Exposition d’art", es: "Exposición de arte", ptBR: "Exposição de arte", th: "นิทรรศการศิลปะ",
        it: "Mostra d’arte", vi: "Triển lãm nghệ thuật", id: "Pameran seni"
    )

    static let teamLunch = Self(
        ja: "ランチ会", en: "Team Lunch", ko: "점심 모임", zhHans: "午餐聚会", zhHant: "午餐聚會", de: "Mittagessen im Team",
        fr: "Déjeuner d’équipe", es: "Comida de equipo", ptBR: "Almoço da equipe", th: "มื้อเที่ยงกับทีม",
        it: "Pranzo di squadra", vi: "Ăn trưa cùng nhóm", id: "Makan siang tim"
    )

    static let holidayTrip = Self(
        ja: "クリスマス旅行", en: "Holiday Trip", ko: "연말 여행", zhHans: "圣诞旅行", zhHant: "聖誕旅行", de: "Weihnachtsreise",
        fr: "Voyage de Noël", es: "Viaje de Navidad", ptBR: "Viagem de Natal", th: "เที่ยวช่วงคริสต์มาส",
        it: "Viaggio di Natale", vi: "Du lịch dịp Giáng sinh", id: "Liburan Natal"
    )

    static let finishSlides = Self(
        ja: "デザインスライドを仕上げる", en: "Finish design deck", ko: "디자인 슬라이드 마무리", zhHans: "完成设计演示文稿", zhHant: "完成設計簡報",
        de: "Entwurfsfolien fertigstellen", fr: "Finaliser la présentation", es: "Terminar la presentación",
        ptBR: "Finalizar os slides", th: "ทำสไลด์ออกแบบให้เสร็จ", it: "Finire le diapositive",
        vi: "Hoàn thiện bài trình bày", id: "Selesaikan presentasi desain"
    )

    static let finalCheck = Self(
        ja: "最終チェックと共有", en: "Final check & share", ko: "최종 확인 및 공유", zhHans: "最终检查并分享", zhHant: "最終檢查並分享",
        de: "Noch einmal prüfen und teilen", fr: "Relire et partager", es: "Revisar y compartir",
        ptBR: "Revisar e compartilhar", th: "ตรวจรอบสุดท้ายแล้วส่งให้ทีม", it: "Ricontrollare e condividere",
        vi: "Kiểm tra lần cuối rồi gửi", id: "Periksa lagi dan bagikan"
    )

    static let confirmHotel = Self(
        ja: "週末の旅行ホテルを確認", en: "Confirm weekend hotel", ko: "주말 여행 호텔 확인", zhHans: "确认周末旅行酒店",
        zhHant: "確認週末旅行飯店", de: "Hotelbuchung prüfen", fr: "Confirmer la réservation", es: "Confirmar el hotel",
        ptBR: "Confirmar o hotel", th: "ยืนยันโรงแรมสำหรับสุดสัปดาห์", it: "Confermare l’albergo",
        vi: "Xác nhận đặt phòng", id: "Konfirmasi pesanan hotel"
    )

    static let arrivalTime = Self(
        ja: "チェックイン時間をメモ", en: "Note check-in time", ko: "체크인 시간 메모", zhHans: "记录入住时间", zhHant: "記錄入住時間",
        de: "Ankunftszeit notieren", fr: "Noter l’heure d’arrivée", es: "Anotar la hora de entrada",
        ptBR: "Anotar o horário de entrada", th: "จดเวลาเข้าที่พัก", it: "Segnare l’orario di arrivo",
        vi: "Ghi giờ nhận phòng", id: "Catat jam kedatangan"
    )

    static let replyEmail = Self(
        ja: "朝のメール返信", en: "Reply to morning emails", ko: "아침 이메일 답장", zhHans: "回复早间邮件", zhHant: "回覆早間郵件",
        de: "E-Mails beantworten", fr: "Répondre aux courriels", es: "Contestar los correos",
        ptBR: "Responder aos e-mails", th: "ตอบอีเมลช่วงเช้า", it: "Rispondere alla posta",
        vi: "Trả lời thư buổi sáng", id: "Balas surel pagi"
    )

    static let organizePhotos = Self(
        ja: "写真アルバムを整理する", en: "Organize photo album", ko: "사진 앨범 정리하기", zhHans: "整理照片相册", zhHant: "整理照片相簿",
        de: "Fotoalbum sortieren", fr: "Trier les photos", es: "Ordenar el álbum de fotos",
        ptBR: "Organizar o álbum de fotos", th: "จัดอัลบั้มรูป", it: "Riordinare l’album di foto",
        vi: "Sắp xếp ảnh", id: "Rapikan album foto"
    )

    // MARK: - Memo and habits

    static let weekendMemo = Self(
        ja: "・週末の持ち物：カメラ、充電器、文庫本\n・行きたいカフェ：清澄白河のロースタリー\n・今月の目標：朝の散歩と読書を毎日つづける",
        en: "• Weekend bag: camera, charger, book\n• Cafe to try: Kiyosumi Roastery\n• Monthly goal: daily walk & 20m reading",
        ko: "• 주말 준비물: 카메라, 충전기, 책\n• 가고 싶은 카페: 성수동 로스터리\n• 이번 달 목표: 아침 산책과 독서 매일 이어가기",
        zhHans: "• 周末清单：相机、充电器、随身书\n• 想去的店：手冲咖啡烘焙馆\n• 本月目标：坚持每天晨间散步和阅读",
        zhHant: "• 週末清單：相機、充電器、隨身書\n• 想去的店：手沖咖啡烘焙館\n• 本月目標：堅持每天晨間散步和閱讀",
        de: "• Einpacken: Kamera, Ladekabel, Buch\n• In Kiyosumi einen Kaffee trinken\n• Täglich spazieren und 20 Minuten lesen",
        fr: "• À emporter : appareil photo, chargeur, livre\n• Essayer la brûlerie de Kiyosumi\n• Marcher et lire 20 minutes par jour",
        es: "• Llevar cámara, cargador y un libro\n• Probar el café de Kiyosumi\n• Pasear y leer 20 minutos al día",
        ptBR: "• Levar câmera, carregador e livro\n• Conhecer o café em Kiyosumi\n• Caminhar e ler 20 minutos por dia",
        th: "• ของที่ต้องเอาไป: กล้อง ที่ชาร์จ หนังสือ\n• แวะโรงคั่วกาแฟคิโยซูมิ\n• เดินตอนเช้าและอ่านหนังสือวันละ 20 นาที",
        it: "• Portare macchina fotografica, caricatore e libro\n• Provare il caffè a Kiyosumi\n• Camminare e leggere 20 minuti al giorno",
        vi: "• Mang máy ảnh, sạc và sách\n• Ghé tiệm cà phê ở Kiyosumi\n• Đi bộ và đọc sách 20 phút mỗi ngày",
        id: "• Bawa kamera, pengisi daya, dan buku\n• Coba kedai kopi di Kiyosumi\n• Jalan pagi dan baca buku 20 menit tiap hari"
    )

    static let readHabit = Self(
        ja: "読書 20分", en: "Read 20 min", ko: "독서 20분", zhHans: "阅读 20分钟", zhHant: "閱讀 20分鐘",
        de: "20 Minuten lesen", fr: "Lire 20 min", es: "Leer 20 min", ptBR: "Ler por 20 min",
        th: "อ่านหนังสือ 20 นาที", it: "Leggere per 20 min", vi: "Đọc sách 20 phút", id: "Membaca 20 menit"
    )

    static let meditateHabit = Self(
        ja: "瞑想 10分", en: "Meditate 10m", ko: "명상 10분", zhHans: "冥想 10分钟", zhHant: "冥想 10分鐘",
        de: "10 Minuten meditieren", fr: "Méditer 10 min", es: "Meditar 10 min", ptBR: "Meditar por 10 min",
        th: "นั่งสมาธิ 10 นาที", it: "Meditare per 10 min", vi: "Thiền 10 phút", id: "Meditasi 10 menit"
    )

    static let workoutHabit = Self(
        ja: "筋トレ・ストレッチ", en: "Workout", ko: "근력 운동", zhHans: "力量拉伸", zhHant: "肌力伸展", de: "Krafttraining",
        fr: "Renforcement musculaire", es: "Ejercicios de fuerza", ptBR: "Musculação", th: "ฝึกกล้ามเนื้อ",
        it: "Esercizi di forza", vi: "Tập sức mạnh", id: "Latihan kekuatan"
    )

    static let waterHabit = Self(
        ja: "水を2L飲む", en: "Drink 2L Water", ko: "물 2L 마시기", zhHans: "喝水 2L", zhHant: "喝水 2L",
        de: "2 Liter Wasser trinken", fr: "Boire 2 litres d’eau", es: "Beber 2 litros de agua",
        ptBR: "Beber 2 litros de água", th: "ดื่มน้ำ 2 ลิตร", it: "Bere 2 litri d’acqua", vi: "Uống 2 lít nước",
        id: "Minum 2 liter air"
    )

    // MARK: - Countdowns and weather

    static let okinawaTrip = Self(
        ja: "沖縄・夏休み旅行", en: "Okinawa Beach Trip", ko: "오키나와 여름 여행", zhHans: "冲绳海岛旅行", zhHant: "沖繩海島旅行",
        de: "Reise nach Okinawa", fr: "Voyage à Okinawa", es: "Viaje a Okinawa", ptBR: "Viagem a Okinawa",
        th: "เที่ยวโอกินาวะ", it: "Viaggio a Okinawa", vi: "Du lịch Okinawa", id: "Liburan ke Okinawa"
    )

    static let booked = Self(
        ja: "予約した日", en: "Booked", ko: "예약한 날", zhHans: "预订日", zhHant: "預訂日", de: "Buchung", fr: "Réservation",
        es: "Reserva", ptBR: "Reserva", th: "วันจอง", it: "Prenotazione", vi: "Ngày đặt vé", id: "Pemesanan"
    )

    static let untilDeparture = Self(
        ja: "出発まで", en: "until takeoff", ko: "출발까지", zhHans: "距出发", zhHant: "距出發", de: "bis zur Abreise",
        fr: "avant le départ", es: "para salir", ptBR: "até a partida", th: "ก่อนออกเดินทาง",
        it: "alla partenza", vi: "đến ngày đi", id: "menuju keberangkatan"
    )

    static let languageExam = Self(
        ja: "英語試験（TOEIC）", en: "Language Exam", ko: "영어 시험 (TOEIC)", zhHans: "英语考试", zhHant: "英語考試",
        de: "Englischprüfung", fr: "Examen d’anglais", es: "Examen de inglés", ptBR: "Prova de inglês",
        th: "สอบภาษาอังกฤษ", it: "Esame d’inglese", vi: "Thi tiếng Anh", id: "Ujian bahasa Inggris"
    )

    static let studyStart = Self(
        ja: "勉強開始", en: "Started", ko: "공부 시작", zhHans: "开始备考", zhHant: "開始備考", de: "Lernbeginn",
        fr: "Début des révisions", es: "Inicio del estudio", ptBR: "Início dos estudos", th: "เริ่มอ่านหนังสือ",
        it: "Inizio dello studio", vi: "Bắt đầu ôn thi", id: "Mulai belajar"
    )

    static let untilExam = Self(
        ja: "本番まで", en: "until exam", ko: "시험까지", zhHans: "距考试", zhHant: "距考試", de: "bis zur Prüfung",
        fr: "avant l’examen", es: "para el examen", ptBR: "até a prova", th: "ก่อนสอบ", it: "all’esame",
        vi: "đến ngày thi", id: "menuju ujian"
    )

    static let birthday = Self(
        ja: "誕生日", en: "Birthday", ko: "생일", zhHans: "生日", zhHant: "生日", de: "Geburtstag", fr: "Anniversaire",
        es: "Cumpleaños", ptBR: "Aniversário", th: "วันเกิด", it: "Compleanno", vi: "Sinh nhật",
        id: "Ulang tahun"
    )

    static let usingLifelify = Self(
        ja: "lifelifyを始めて", en: "Using lifelify", ko: "lifelify 시작", zhHans: "使用 lifelify",
        zhHant: "使用 lifelify", de: "Mein Start mit lifelify", fr: "Mes débuts sur lifelify",
        es: "Mi inicio en lifelify", ptBR: "Meu início no lifelify", th: "วันแรกที่ใช้ lifelify",
        it: "Il mio inizio con lifelify", vi: "Ngày đầu dùng lifelify", id: "Mulai memakai lifelify"
    )

    static let parisGoal = Self(
        ja: "パリ旅行・貯金目標", en: "Paris Trip Goal", ko: "파리 여행 목표", zhHans: "巴黎旅行目标", zhHant: "巴黎旅行目標",
        de: "Sparen für Paris", fr: "Économiser pour Paris", es: "Ahorrar para París",
        ptBR: "Economizar para Paris", th: "เก็บเงินไปปารีส", it: "Risparmi per Parigi",
        vi: "Tiết kiệm đi Paris", id: "Menabung untuk ke Paris"
    )

    static let savingStart = Self(
        ja: "スタート", en: "Start", ko: "시작", zhHans: "起点", zhHant: "起點", de: "Sparbeginn",
        fr: "Début de l’épargne", es: "Primer ahorro", ptBR: "Início da economia", th: "เริ่มเก็บเงิน",
        it: "Primo risparmio", vi: "Bắt đầu tiết kiệm", id: "Mulai menabung"
    )

    static let untilGoal = Self(
        ja: "目標日まで", en: "until goal", ko: "목표일까지", zhHans: "距目标", zhHant: "距目標", de: "bis zum Ziel",
        fr: "avant l’objectif", es: "para la meta", ptBR: "até a meta", th: "ก่อนถึงเป้าหมาย",
        it: "al traguardo", vi: "đến ngày mục tiêu", id: "menuju target"
    )

    static let sunny = Self(
        ja: "晴れ", en: "Sunny", ko: "맑음", zhHans: "晴", zhHant: "晴朗", de: "Sonnig", fr: "Ensoleillé",
        es: "Soleado", ptBR: "Ensolarado", th: "แดดออก", it: "Soleggiato", vi: "Trời nắng", id: "Cerah"
    )

    // MARK: - Letters

    static let futureLetter = Self(
        ja: "1年後の自分へ。毎日の小さな記録が、きっと今の自分を支えてくれているはず。自分のペースで毎日を楽しめていますか？",
        en: "To my future self one year from now: I hope these daily logs remind you how far you've come. Keep enjoying each day at your own pace.",
        ko: "1년 뒤의 나에게. 매일의 작은 기록이 지금의 나를 단단하게 만들어 주었을 거야. 나만의 속도로 매일을 잘 즐기고 있니?",
        zhHans: "写给一年后的自己：希望这些每天的小记录，能让你看到一路走来的积累。现在也在按自己的节奏生活吗？",
        zhHant: "寫給一年後的自己：希望這些每天的小紀錄，能讓你看到一路走來的累積。現在也在按自己的步調生活嗎？",
        de: "An mein Ich in einem Jahr. Blättere mal zurück und schau, wie weit du gekommen bist. Nimmst du dir noch Zeit für die kleinen Dinge?",
        fr: "À moi dans un an. Relis ces petites notes pour voir le chemin parcouru. Est-ce que tu prends toujours le temps de savourer tes journées ?",
        es: "Para mí dentro de un año. Ojalá al leer estas páginas veas todo lo que has avanzado. ¿Sigues disfrutando de cada día a tu ritmo?",
        ptBR: "Para mim daqui a um ano. Espero que, ao reler estas páginas, você perceba o quanto já caminhou. Ainda consegue aproveitar cada dia no seu ritmo?",
        th: "ถึงตัวฉันในอีกหนึ่งปี ลองย้อนอ่านบันทึกดูนะ เราเดินมาไกลแค่ไหนแล้ว ยังมีเวลาสนุกกับเรื่องเล็ก ๆ ในแต่ละวันอยู่ไหม",
        it: "A me tra un anno. Rileggi queste pagine e guarda quanta strada hai fatto. Riesci ancora a goderti le giornate con i tuoi tempi?",
        vi: "Gửi mình của một năm sau. Lật lại mấy trang này để xem mình đã đi được bao xa nhé. Dạo này mình còn dành thời gian tận hưởng mỗi ngày không?",
        id: "Untuk diriku setahun lagi. Coba baca kembali catatan kecil ini dan lihat seberapa jauh kamu sudah melangkah. Masih sempat menikmati hari dengan caramu sendiri?"
    )

    static let coastalLetter = Self(
        ja: "海を見ながら書いた手紙。忙しい季節が来ても、週末に深呼吸する時間を忘れずにいよう。",
        en: "Written by the coast. Even during busy weeks, don't forget to pause and take a deep breath on weekends.",
        ko: "바다를 보며 쓴 편지. 바쁜 계절이 와도 주말에는 꼭 숨 고르는 시간을 갖자.", zhHans: "在海边写下的信。即使再忙，周末也别忘了留出深呼吸的时间。",
        zhHant: "在海邊寫下的信。即使再忙，週末也別忘了留出深呼吸的時間。",
        de: "Ich schreibe dir vom Meer. Auch in vollen Wochen möchte ich mir am Wochenende Zeit zum Durchatmen nehmen.",
        fr: "Je t’écris au bord de la mer. Même quand les semaines sont chargées, garde un moment pour souffler le week-end.",
        es: "Escribo junto al mar. Incluso en las semanas más ajetreadas, acuérdate de parar un rato el fin de semana.",
        ptBR: "Escrevo olhando o mar. Mesmo nas semanas corridas, lembre de reservar um tempo para respirar no fim de semana.",
        th: "เขียนจดหมายฉบับนี้อยู่ริมทะเล ถึงสัปดาห์ไหนจะยุ่งแค่ไหน ก็อย่าลืมหาเวลาพักหายใจในวันหยุดนะ",
        it: "Scrivo in riva al mare. Anche nelle settimane più intense, ricordati di fermarti a riprendere fiato nel fine settimana.",
        vi: "Mình viết thư này bên bờ biển. Tuần có bận đến đâu, cuối tuần cũng nhớ dành chút thời gian để nghỉ ngơi nhé.",
        id: "Surat ini kutulis di tepi laut. Sesibuk apa pun pekanmu, luangkan waktu untuk rehat di akhir pekan, ya."
    )

    static let habitLetter = Self(
        ja: "新しい習慣を始めた日の記録。朝の散歩と読書、ちゃんと続いているかな？小さな積み上げが一番強い！",
        en: "Note from day one of my new routine—are morning walks and daily reading still going strong?",
        ko: "새 습관을 시작한 날의 기록. 아침 산책과 독서, 지금도 꾸준히 이어가고 있겠지?", zhHans: "开始新习惯那天的记录：晨间散步和阅读现在还坚持着吗？点滴积累最有力量！",
        zhHant: "開始新習慣那天的紀錄：晨間散步和閱讀現在還堅持著嗎？點滴累積最有力量！",
        de: "Heute habe ich mit dem Spazierengehen und Lesen angefangen. Sind die beiden schon ein fester Teil deines Morgens?",
        fr: "Aujourd’hui, j’ai commencé à marcher et à lire chaque matin. Ces petits rendez-vous font-ils toujours partie de tes journées ?",
        es: "Hoy he empezado a pasear y leer por las mañanas. ¿Sigues guardando ese ratito para ti?",
        ptBR: "Hoje comecei a caminhar e ler de manhã. Esses pequenos hábitos ainda fazem parte dos seus dias?",
        th: "วันนี้เป็นวันแรกที่เริ่มเดินเล่นและอ่านหนังสือตอนเช้า ยังทำสองอย่างนี้อยู่ไหม ค่อย ๆ ทำไปทีละวันนะ",
        it: "Oggi ho iniziato a camminare e a leggere al mattino. Riesci ancora a ritagliarti quel momento tutto tuo?",
        vi: "Hôm nay mình bắt đầu đi bộ và đọc sách mỗi sáng. Đến lúc đọc thư này, mình còn giữ hai thói quen ấy không nhỉ?",
        id: "Hari ini aku mulai jalan pagi dan membaca setiap hari. Saat surat ini dibuka, apa dua kebiasaan itu masih kamu jalani?"
    )

    // MARK: - Shopping

    static let grocery = Self(
        ja: "スーパー", en: "Grocery", ko: "마트", zhHans: "超市", zhHant: "超市", de: "Supermarkt", fr: "Supermarché",
        es: "Supermercado", ptBR: "Supermercado", th: "ซูเปอร์มาร์เก็ต", it: "Supermercato", vi: "Siêu thị",
        id: "Pasar swalayan"
    )

    static let pharmacy = Self(
        ja: "ドラッグストア", en: "Pharmacy", ko: "드럭스토어", zhHans: "药妆店", zhHant: "藥妝店", de: "Drogerie",
        fr: "Parapharmacie", es: "Droguería", ptBR: "Farmácia", th: "ร้านขายยา", it: "Farmacia", vi: "Nhà thuốc",
        id: "Apotek"
    )

    static let stationery = Self(
        ja: "文房具・雑貨", en: "Stationery", ko: "문구·잡화", zhHans: "文具杂货", zhHant: "文具雜貨", de: "Schreibwarenladen",
        fr: "Papeterie", es: "Papelería", ptBR: "Papelaria", th: "ร้านเครื่องเขียน", it: "Cartoleria",
        vi: "Văn phòng phẩm", id: "Toko alat tulis"
    )

    static let milk = Self(
        ja: "牛乳", en: "Organic Milk", ko: "우유", zhHans: "纯牛奶", zhHant: "鮮奶", de: "Bio-Milch", fr: "Lait bio",
        es: "Leche ecológica", ptBR: "Leite orgânico", th: "นมสดออร์แกนิก", it: "Latte biologico",
        vi: "Sữa tươi hữu cơ", id: "Susu organik"
    )

    static let wholeMilk = Self(
        ja: "成分無調整 1L", en: "1L whole", ko: "무지방 1L", zhHans: "1L 装", zhHant: "1L 裝", de: "Vollmilch, 1 l",
        fr: "Entier, 1 L", es: "Entera, 1 l", ptBR: "Integral, 1 L", th: "ชนิดเต็มมันเนย 1 ลิตร",
        it: "Intero, 1 l", vi: "Nguyên kem, 1 lít", id: "Susu murni, 1 liter"
    )

    static let sourdough = Self(
        ja: "食パン", en: "Sourdough Bread", ko: "식빵", zhHans: "吐司面包", zhHant: "吐司麵包", de: "Sauerteigbrot",
        fr: "Pain au levain", es: "Pan de masa madre", ptBR: "Pão de fermentação natural", th: "ขนมปังซาวร์โด",
        it: "Pane a lievitazione naturale", vi: "Bánh mì men tự nhiên", id: "Roti fermentasi alami"
    )

    static let oneLoaf = Self(
        ja: "6枚切り", en: "1 loaf", ko: "6조각", zhHans: "厚切", zhHant: "厚片", de: "1 Laib", fr: "1 miche",
        es: "1 hogaza", ptBR: "1 unidade", th: "1 ก้อน", it: "1 pagnotta", vi: "1 ổ", id: "1 buah"
    )

    static let avocados = Self(
        ja: "アボカド", en: "Avocados", ko: "아보카도", zhHans: "牛油果", zhHant: "酪梨", de: "Avocados", fr: "Avocats",
        es: "Aguacates", ptBR: "Abacates", th: "อะโวคาโด", it: "Avocado", vi: "Quả bơ", id: "Alpukat"
    )

    static let twoRipe = Self(
        ja: "食べ頃を2個", en: "2 ripe", ko: "잘 익은 것 2개", zhHans: "2个熟的", zhHant: "2顆熟的", de: "2 reife Früchte",
        fr: "2 bien mûrs", es: "2 maduros", ptBR: "2 maduros", th: "สุกกำลังดี 2 ลูก", it: "2 ben maturi",
        vi: "2 quả chín", id: "2 buah matang"
    )

    static let coffeeBeans = Self(
        ja: "コーヒー豆", en: "Coffee Beans", ko: "원두 커피", zhHans: "咖啡豆", zhHant: "咖啡豆", de: "Kaffeebohnen",
        fr: "Café en grains", es: "Café en grano", ptBR: "Café em grãos", th: "เมล็ดกาแฟ", it: "Caffè in grani",
        vi: "Cà phê hạt", id: "Biji kopi"
    )

    static let mediumRoast = Self(
        ja: "中煎り・200g", en: "Medium roast 200g", ko: "미디엄 로스트 200g", zhHans: "中度烘焙 200g", zhHant: "中焙 200g",
        de: "Mittlere Röstung, 200 g", fr: "Torréfaction moyenne, 200 g", es: "Tueste medio, 200 g",
        ptBR: "Torra média, 200 g", th: "คั่วกลาง 200 กรัม", it: "Tostatura media, 200 g", vi: "Rang vừa, 200 g",
        id: "Sangrai sedang, 200 g"
    )

    static let tomatoes = Self(
        ja: "トマト", en: "Cherry Tomatoes", ko: "방울토마토", zhHans: "番茄", zhHant: "番茄", de: "Kirschtomaten",
        fr: "Tomates cerises", es: "Tomates cereza", ptBR: "Tomate-cereja", th: "มะเขือเทศเชอร์รี",
        it: "Pomodorini", vi: "Cà chua bi", id: "Tomat ceri"
    )

    static let toner = Self(
        ja: "化粧水", en: "Facial Toner", ko: "토너", zhHans: "爽肤水", zhHant: "化妝水", de: "Gesichtswasser",
        fr: "Lotion tonique", es: "Tónico facial", ptBR: "Tônico facial", th: "โทนเนอร์เช็ดหน้า",
        it: "Tonico viso", vi: "Nước cân bằng da", id: "Penyegar wajah"
    )

    static let refillPack = Self(
        ja: "詰め替え用", en: "Refill pack", ko: "리필용", zhHans: "补充装", zhHant: "補充包", de: "Nachfüllpackung",
        fr: "Écorecharge", es: "Recambio", ptBR: "Refil", th: "ถุงเติม", it: "Ricarica", vi: "Túi thay thế",
        id: "Kemasan isi ulang"
    )

    static let toothbrush = Self(
        ja: "歯ブラシ", en: "Toothbrush", ko: "칫솔", zhHans: "牙刷", zhHant: "牙刷", de: "Zahnbürste",
        fr: "Brosse à dents", es: "Cepillo de dientes", ptBR: "Escova de dentes", th: "แปรงสีฟัน",
        it: "Spazzolino", vi: "Bàn chải đánh răng", id: "Sikat gigi"
    )

    static let handCream = Self(
        ja: "ハンドクリーム", en: "Hand Cream", ko: "핸드크림", zhHans: "护手霜", zhHant: "護手霜", de: "Handcreme",
        fr: "Crème pour les mains", es: "Crema de manos", ptBR: "Creme para as mãos", th: "ครีมทามือ",
        it: "Crema per le mani", vi: "Kem dưỡng tay", id: "Krim tangan"
    )

    static let gridNotebook = Self(
        ja: "方眼ノート A5", en: "Grid Notebook A5", ko: "모눈 노트 A5", zhHans: "A5 方格笔记本", zhHant: "A5 方格筆記本",
        de: "Kariertes Heft A5", fr: "Cahier quadrillé A5", es: "Cuaderno cuadriculado A5",
        ptBR: "Caderno quadriculado A5", th: "สมุดตาราง A5", it: "Quaderno a quadretti A5", vi: "Sổ ô vuông A5",
        id: "Buku kotak-kotak A5"
    )

    static let penRefill = Self(
        ja: "ボールペン替芯", en: "Pen Refill", ko: "볼펜 리필심", zhHans: "中性笔替芯", zhHant: "原子筆筆芯",
        de: "Kugelschreibermine", fr: "Recharge pour stylo", es: "Recambio de bolígrafo",
        ptBR: "Carga de caneta", th: "ไส้ปากกาลูกลื่น", it: "Ricarica per penna", vi: "Ruột bút bi",
        id: "Isi ulang pulpen"
    )

    static let blackInk = Self(
        ja: "0.5mm 黒", en: "0.5mm Black", ko: "0.5mm 검정", zhHans: "0.5mm 黑色", zhHant: "0.5mm 黑色",
        de: "Schwarz, 0,5 mm", fr: "Noire, 0,5 mm", es: "Negro, 0,5 mm", ptBR: "Preta, 0,5 mm",
        th: "สีดำ 0.5 มม.", it: "Nera, 0,5 mm", vi: "Mực đen, 0,5 mm", id: "Hitam, 0,5 mm"
    )

    // MARK: - Countdown widget

    static let bookingElapsed = Self(
        ja: "予約した日から 60日経過", en: "60 days since booked", ko: "예약한 날부터 60일 경과", zhHans: "预订至今已过 60 天",
        zhHant: "預訂至今已過 60 天", de: "Vor 60 Tagen gebucht", fr: "Réservé il y a 60 jours",
        es: "Reserva de hace 60 días", ptBR: "Reserva feita há 60 dias", th: "จองเมื่อ 60 วันก่อน",
        it: "Prenotato 60 giorni fa", vi: "Đã đặt vé 60 ngày trước", id: "Dipesan 60 hari lalu"
    )

    static let remainingPrefix = Self(
        ja: "あと", en: "", ko: "D-", zhHans: "还剩", zhHant: "還剩", de: "Noch", fr: "Encore", es: "Quedan",
        ptBR: "Faltam", th: "อีก", it: "Ancora", vi: "Còn", id: "Tersisa"
    )

    static let daysUnit = Self(
        ja: "日", en: "days", ko: "일", zhHans: "天", zhHant: "天", de: "Tage", fr: "jours", es: "días",
        ptBR: "dias", th: "วัน", it: "giorni", vi: "ngày", id: "hari"
    )
}
#endif
