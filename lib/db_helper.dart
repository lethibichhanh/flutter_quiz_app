import 'package:sqflite/sqflite.dart';
import 'question.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  static Database? _db;

  DBHelper._internal();

  static DBHelper get instance => _instance;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'quiz.db');
    return await openDatabase(
      path,
      version: 5, // Tăng phiên bản database để đảm bảo bảng mới được tạo
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE questions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            topic_id INTEGER,
            qnum INTEGER,
            title TEXT,
            option_a TEXT,
            option_b TEXT,
            option_c TEXT,
            option_d TEXT,
            answer TEXT,
            mandatory INTEGER,
            status TEXT,
            image_path TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE exam_history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            total_questions INTEGER,
            correct_answers INTEGER,
            timestamp TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE exam_answers(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            exam_history_id INTEGER,
            question_id INTEGER,
            user_answer TEXT,
            is_correct INTEGER
          )
        ''');
        await insertDemoQuestions(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 5) {
          if (oldVersion < 2) {
            await db.execute('ALTER TABLE questions ADD COLUMN image_path TEXT;');
          }
          if (oldVersion < 3) {
            await db.execute('''
              CREATE TABLE exam_history(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                total_questions INTEGER,
                correct_answers INTEGER,
                timestamp TEXT
              )
            ''');
          }
          if (oldVersion < 4) {
            await db.execute('''
              CREATE TABLE exam_answers(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                exam_history_id INTEGER,
                question_id INTEGER,
                user_answer TEXT,
                is_correct INTEGER
              )
            ''');
          }
          await insertDemoQuestions(db);
        }
      },
    );
  }

  /// Xóa toàn bộ database
  Future<void> deleteDB() async {
    String path = join(await getDatabasesPath(), 'quiz.db');
    await deleteDatabase(path);
    _db = null;
  }

  Future<void> insertDemoQuestions([Database? database]) async {
    final dbInstance = database ?? await db;

    List<Question> demoQuestions = [
      // ===== Dữ liệu câu hỏi mới từ bạn đã được làm sạch =====
      // ================== CHƯƠNG 1 ==================
      Question(topicId:1,qnum:45,title:'Người lái xe phải giảm tốc độ có tín hiệu rẽ phải và đi sát về bên phải của phần đường xe chạy trong các trường hợp nào dưới đây?',optionA:'Khi xe chạy phía trước có tín hiệu vượt xe khác.',optionB:'Khi phía trước có xe chạy ngược chiều',optionC:'Khi xe sau xin vượt nếu đủ điều kiện an toàn.',optionD:'Khi xe sau có tín hiệu vượt bên phải.',answer:'c',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:46,title:'Vượt xe là gì?',optionA:'Là tình huống giao thông trên đường mà mỗi chiều đường xe chạy chỉ có một làn đường dành cho xe cơ giới, xe đi phía sau di chuyển sang bên trái để di chuyển lên trước xe phía trước.',optionB:'Là tình huống giao thông trên đường có từ hai làn đường dành cho xe cơ giới cùng chiều trở lên được phân biệt bằng vạch kẻ đường, xe đi phía sau di chuyển lên trước xe phía trước theo quy tắc sử dụng làn đường',optionC:'',optionD:'',answer:'b',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:47,title:'Người lái xe được phép vượt xe trên cầu hẹp có một làn đường, đường cong có tầm nhìn bị hạn chế hay không?',optionA:'Được phép vượt khi đường vắng',optionB:'Không được phép vượt.',optionC:'Được phép vượt khi có việc gấp',optionD:'',answer:'b',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:48,title:'Muốn vượt xe phía trước người lái xe mô tô phải có tín hiệu như thế nào dưới đây để bảo đảm an toàn?',optionA:'Bấm còi liên tục để xe phía trước biết xe mình xin vượt.',optionB:'Rú ga liên tục để xe phía trước biết xe mình xin vượt.',optionC:'Báo hiệu nhấp nháy bằng đèn chiếu sáng phía trước hoặc còi.',optionD:'',answer:'c',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:49,title:'Khi lái xe trong khu đông dân cư, khu vực cơ sở khám bệnh, chữa bệnh trừ các khu vực có biển cấm sử dụng còi, người lái xe được sử dụng còi trong thời gian nào?',optionA:'Từ 22 giờ ngày hôm trước đến 05 giờ ngày hôm sau.',optionB:'Từ 05 giờ đến 22 giờ.',optionC:'Từ 23 giờ ngày hôm trước đến 05 giờ sáng hôm sau.',optionD:'',answer:'b',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:50,title:'Phương tiện tham gia giao thông đường bộ chỉ được sử dụng tín hiệu còi trong các trường hợp nào sau đây?',optionA:'Để báo hiệu cho người tham gia giao thông đường bộ khi xuất hiện tình huống có thể mất an toàn giao thông hoặc báo hiệu chuẩn bị vượt xe.',optionB:'Để báo hiệu cho người tham gia giao thông đường bộ từ 22 giờ ngày hôm trước đến 05 giờ ngày hôm sau trong khu đông dân cư, khu vực cơ sở khám bệnh, chữa bệnh, trừ xe ưu tiên.',optionC:'Cả hai ý trên.',optionD:'',answer:'a',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:51,title:'Người lái xe sử dụng đèn như thế nào khi đi trên các đoạn đường qua khu đông dân cư có hệ thống chiếu sáng đang hoạt động?',optionA:'Chỉ bật đèn chiếu xa (đèn pha).',optionB:'Bật đèn chiếu xa (đèn pha) khi đường vắng, bật đèn chiếu gần (đèn cốt) khi có xe đi ngược chiều',optionC:'Chỉ bật đèn chiếu gần (đèn cốt).',optionD:'',answer:'c',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:52,title:'Khi điều khiển phương tiện tham gia giao thông, hành vi nào sau đây bị cấm?',optionA:'Dùng tay cầm và sử dụng điện thoại hoặc thiết bị điện tử khác.',optionB:'Chỉ được chở người trên thùng xe ô tô chở hàng trong trường hợp chở người đi làm nhiệm vụ cứu nạn, cứu hộ, phòng, chống thiên tai, dịch bệnh hoặc thực hiện nhiệm vụ khẩn cấp.',optionC:'',optionD:'',answer:'a',mandatory:true, status: 'active'),
      Question(topicId:1,qnum:53,title:'Người lái xe không được vượt xe khác khi gặp trường hợp nào dưới đây?',optionA:'Trên cầu hẹp có một làn đường; nơi đường giao nhau, đường bộ giao nhau cùng mức với đường sắt; khi gặp xe ưu tiên.',optionB:'Trên cầu có từ 02 làn xe trở lên',optionC:'Trên đường có 02 làn đường được phân chia làn bằng vạch kẻ nét đứt',optionD:'',answer:'a',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:54,title:'Nơi nào cấm quay đầu xe?',optionA:'Ở phần đường dành cho người đi bộ qua đường, trên cầu, đầu cầu, gầm cầu vượt, ngầm',optionB:'Tại nơi đường bộ giao nhau cùng mức với đường sắt, đường hẹp, đường dốc, đoạn đường cong tầm nhìn bị che khuất, trên đường cao tốc, trong hầm đường bộ, trên đường một chiều',optionC:'Cả hai ý trên.',optionD:'',answer:'c',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:55,title:'Người lái xe không được quay đầu xe trong các trường hợp nào dưới đây?',optionA:'Ở phần đường dành cho người đi bộ qua đường, trên cầu, đầu cầu, trên đường cao tốc, tại nơi đường bộ giao nhau cùng mức với đường sắt, đường hẹp, đường dốc.',optionB:'Ở phía trước hoặc phía sau của phần đường dành cho người đi bộ qua đường, trên đường quốc lộ.',optionC:'Cả hai ý trên.',optionD:'',answer:'a',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:56,title:'Trước khi cho xe chuyển hướng, người lái xe phải làm gì để bảo đảm an toàn giao thông?',optionA:'Phải quan sát, bảo đảm khoảng cách an toàn với xe phía sau.',optionB:'Giảm tốc độ và có tín hiệu báo hướng rẽ.',optionC:'Chuyển dần sang làn gần nhất với hướng rẽ. Khi bảo đảm an toàn, không gây trở ngại cho người và phương tiện khác mới được chuyển hướng.',optionD:'Cả ba ý trên.',answer:'d',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:57,title:'Khi chuyển làn đường, người lái xe phải bật đèn tín hiệu báo rẽ như thế nào là đúng quy tắc giao thông?',optionA:'Khi bắt đầu chuyển làn đường.',optionB:'Trước khi thay đổi làn đường.',optionC:'Sau khi thay đổi làn đường.',optionD:'',answer:'b',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:58,title:'Người lái xe không được lùi xe ở những khu vực nào dưới đây?',optionA:'Ở đường một chiều, khu vực cấm dừng, trên phần đường dành cho người đi bộ qua đường.',optionB:'Nơi đường bộ giao nhau, đường bộ giao nhau cùng mức với đường sắt.',optionC:'Nơi tầm nhìn bị che khuất, trong hầm đường bộ, trên đường cao tốc.',optionD:'Cả ba ý trên.',answer:'d',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:59,title:'Người điều khiển phương tiện tham gia giao thông không được dừng xe, đỗ xe ở những vị trí nào sau đây?',optionA:'Trên miệng cống thoát nước, miệng hầm của đường điện thoại, điện cao thế, chỗ dành riêng cho xe chữa cháy lấy nước.',optionB:'Trong phạm vi an toàn của đường sắt.',optionC:'Cả hai ý trên.',optionD:'',answer:'c',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:60,title:'Trên đường phố, người điều khiển phương tiện tham gia giao thông đường bộ được dừng xe, đỗ xe sát theo lề đường, vỉa hè phía bên phải theo chiều đi của mình; bánh xe gần nhất không được cách xa lề đường, vỉa hè không quá bao nhiêu mét trong các trường hợp dưới đây và không gây cản trở, nguy hiểm cho người và phương tiện tham gia giao thông đường bộ?',optionA:'0,25 mét.',optionB:'0,3 mét.',optionC:'0,4 mét.',optionD:'0,5 mét.',answer:'a',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:61,title:'Khi dừng, đỗ xe trên đường phố hẹp, người lái xe ô tô phải dừng, đỗ xe ở vị trí cách xe ô tô đang đỗ ngược chiều khoảng cách tối thiểu là bao nhiêu mét trong các trường hợp dưới đây để bảo đảm an toàn?',optionA:'10 mét.',optionB:'15 mét.',optionC:'20 mét.',optionD:'25 mét.',answer:'c',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:62,title:'Người điều khiển phương tiện tham gia giao thông đường bộ không được dừng xe, đỗ xe tại các vị trí nào sau đây?',optionA:'Nơi có lề đường rộng hoặc khu đất ở bên ngoài phần đường xe chạy.',optionB:'Song song cùng chiều với một xe khác đang dừng, đỗ trên đường; trên đoạn đường cong hoặc gần đầu dốc mà tầm nhìn bị che khuất; bên trái đường một chiều.',optionC:'Cả hai ý trên.',optionD:'',answer:'c',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:63,title:'Người điều khiển xe mô tô hai bánh, xe mô tô ba bánh, xe gắn máy có được phép sử dụng xe để kéo hoặc đẩy các phương tiện khác khi tham gia giao thông không?',optionA:'Được phép.',optionB:'Nếu phương tiện được kéo, đẩy có khối lượng nhỏ hơn phương tiện của mình.',optionC:'Tùy trường hợp.',optionD:'Không được phép.',answer:'d',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:64,title:'Khi điều khiển xe mô tô hai bánh, xe mô tô ba bánh, xe gắn máy, những hành vi nào sau đây không được phép?',optionA:'Buông cả hai tay; đứng, nằm trên xe điều khiển xe; sử dụng chân chống hoặc vật khác quệt xuống đường khi xe đang chạy.',optionB:'Chở tối đa hai người phía sau khi chở người bệnh đi cấp cứu, áp giải người có hành vi vi phạm pháp luật, trẻ em dưới 12 tuổi và người già yếu hoặc người khuyết tật.',optionC:'',optionD:'',answer:'a',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:65,title:'Khi điều khiển xe mô tô hai bánh, xe mô tô ba bánh, xe gắn máy, những hành vi nào sau đây không được phép?',optionA:'Buông cả hai tay; sử dụng xe để kéo, đẩy xe khác, vật khác; sử dụng chân chống hoặc vật khác quệt xuống đường khi xe đang chạy.',optionB:'Sử dụng xe để chở người hoặc hàng hóa; để chân chạm xuống đất khi khởi hành.',optionC:'Đội mũ bảo hiểm; chạy xe đúng tốc độ quy định và chấp hành đúng quy tắc giao thông đường bộ.',optionD:'Chở người ngồi sau dưới 16 tuổi.',answer:'a',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:66,title:'Người được chở trên xe mô tô hai bánh, xe mô tô ba bánh, xe gắn máy khi tham gia giao thông đường bộ không được thực hiện hành vi nào sau đây?',optionA:'Mang, vác vật cồng kềnh.',optionB:'Bám, kéo hoặc đẩy các phương tiện khác.',optionC:'Dùng tay cầm điện thoại hoặc các thiết bị điện tử khác.',optionD:'Ý 1 và ý 2.',answer:'d',mandatory:false, status: 'active'),
      Question(topicId:1,qnum:67,title:'Khi điều khiển xe ô tô rẽ trái tại một ngã tư, người lái xe phải làm gì để bảo đảm an toàn?',optionA:'Đạp ly hợp (côn) hết hành trình và về số 0.',optionB:'Đưa về số thấp để giảm tốc độ.',optionC:'Đưa về số 0 và cho xe chạy từ từ rồi vào số.',optionD:'Sử dụng phanh tay để giảm tốc độ.',answer:'b',mandatory:false, status: 'active'),

      // ================== CHƯƠNG 2 ==================
      Question(topicId:2,qnum:87,title:'Người lái xe không điều khiển xe đi đúng làn đường quy định, phóng nhanh, vượt ẩu, vượt đèn đỏ, đi vào đường cấm được coi là hành vi nào trong các hành vi dưới đây?',optionA:'Là thiếu văn hóa giao thông, vi phạm pháp luật về trật tự, an toàn giao thông đường bộ.',optionB:'Là thiếu văn hóa giao thông.',optionC:'',optionD:'',answer:'a',mandatory:false, status: 'active'),
      Question(topicId:2,qnum:88,title:'Khi sơ cứu người bị tai nạn giao thông đường bộ, có vết thương chảy máu ngoài, phun thành tia và phun mạnh khi mạch đập, bạn phải làm gì dưới đây?',optionA:'Thực hiện cầm máu trực tiếp.',optionB:'Thực hiện cầm máu không trực tiếp (chặn động mạch).',optionC:'',optionD:'',answer:'b',mandatory:false, status: 'active'),
      Question(topicId:2,qnum:89,title:'Người lái xe có văn hóa giao thông khi tham gia giao thông đường bộ phải đáp ứng các điều kiện nào dưới đây?',optionA:'Hiểu biết và chấp hành nghiêm chỉnh pháp luật về giao thông đường bộ; có ý thức trách nhiệm với cộng đồng khi tham gia giao thông; tôn trọng, nhường nhịn, giúp đỡ và ứng xử có văn hóa với những người cùng tham gia giao thông.',optionB:'Điều khiển xe vượt quá tốc độ, đi không đúng làn đường.',optionC:'',optionD:'',answer:'a',mandatory:false, status: 'active'),

      // ================== CHƯƠNG 3 ==================
      Question(topicId:3,qnum:21,title:'Khi điều khiển xe tăng số, người lái xe cần chú ý những điểm gì để bảo đảm an toàn?',optionA:'Không được nhìn xuống buồng lái, cần phải tăng thứ tự từ thấp đến cao, phối hợp các động tác phải nhịp nhàng, chính xác.',optionB:'Nhìn xuống buồng lái để biết chính xác vị trí các tay số, cần phải tăng thứ tự từ thấp đến cao, phối hợp các động tác phải nhịp nhàng, vù ga phải phù hợp với tốc độ.',optionC:'',optionD:'',answer:'a',mandatory:false, status: 'active'),
      Question(topicId:3,qnum:22,title:'Khi điều khiển xe giảm số, người lái xe cần phải chú ý những điểm gì để bảo đảm an toàn?',optionA:'Nhìn xuống buồng lái để biết chính xác vị trí các tay số, cần phải giảm thứ tự từ cao xuống thấp, phối hợp các động tác phải nhịp nhàng, chính xác.',optionB:'Không được nhìn xuống buồng lái, cần phải giảm thứ tự từ cao xuống thấp, phối hợp các động tác phải nhịp nhàng, chính xác, vù ga phải phù hợp với tốc độ.',optionC:'',optionD:'',answer:'b',mandatory:false, status: 'active'),
      Question(topicId:3,qnum:23,title:'Để giảm tốc độ khi ô tô đi xuống đường dốc dài, người lái xe phải thực hiện các thao tác nào để bảo đảm an toàn?',optionA:'Nhả bàn đạp ga, đạp ly hợp (côn) hết hành trình, đạp mạnh phanh chân để giảm tốc độ.',optionB:'Về số thấp phù hợp, nhả bàn đạp ga, kết hợp đạp phanh chân với mức độ phù hợp để giảm tốc độ.',optionC:'Nhả bàn đạp ga, tăng lên số cao, đạp phanh chân với mức độ phù hợp để giảm tốc độ.',optionD:'',answer:'b',mandatory:false, status: 'active'),
      Question(topicId:3,qnum:24,title:'Khi điều khiển ô tô qua đường ngập nước, người lái xe cần thực hiện các thao tác nào để đảm bảo an toàn?',optionA:'Tăng lên số cao, tăng ga và giảm ga liên tục để thay đổi tốc độ, giữ vững tay lái để ô tô vượt qua đoạn đường ngập nước.',optionB:'Đạp ly hợp (côn) hết hành trình, tăng ga và giảm ga liên tục để thay đổi tốc độ, giữ vững tay lái để ô tô vượt qua đoạn đường ngập nước.',optionC:'Quan sát, ước lượng độ ngập nước mà xe ô tô có thể vượt qua an toàn, về số thấp, giữ đều ga và giữ vững tay lái để ô tô vượt qua đoạn đường ngập nước.',optionD:'',answer:'c',mandatory:false, status: 'active'),
      Question(topicId:3,qnum:25,title:'Khi điều khiển xe ô tô tới gần xe chạy ngược chiều vào ban đêm, người lái xe cần thực hiện các thao tác nào để bảo đảm an toàn?',optionA:'Chuyển từ đèn chiếu xa sang đèn chiếu gần; không nhìn thẳng vào đèn của xe chạy ngược chiều mà nhìn chếch sang phía phải theo chiều chuyển động của xe mình.',optionB:'Chuyển từ đèn chiếu gần sang đèn chiếu xa; không nhìn thẳng vào đèn của xe chạy ngược chiều mà nhìn chếch sang phía phải theo chiều chuyển động của xe mình.',optionC:'Chuyển từ đèn chiếu xa sang đèn chiếu gần; nhìn thẳng vào đèn của xe chạy ngược chiều để tránh xe bảo đảm an toàn.',optionD:'',answer:'a',mandatory:false, status: 'active'),
      Question(topicId:3,qnum:26,title:'Khi điều khiển xe ô tô trên đường trơn cần chú ý những điểm gì để bảo đảm an toàn?',optionA:'Giữ vững tay lái cho xe đi đúng vệt bánh xe đi trước, sử dụng số thấp đi chậm, giữ đều ga, đánh lái ngoặt và phanh gấp khi cần thiết.',optionB:'Giữ vững tay lái cho xe đi đúng vệt bánh xe đi trước, sử dụng số thấp đi chậm, gài cầu (nếu có), giữ đều ga, không lấy nhiều lái, không đánh lái ngoặt và phanh gấp.',optionC:'',optionD:'',answer:'b',mandatory:false, status: 'active'),
      Question(topicId:3,qnum:27,title:'Khi động cơ xe ô tô đã khởi động, bảng đồng hồ xuất hiện ký hiệu như hình vẽ dưới đây là báo hiệu tình trạng gì của xe ô tô?',optionA:'Đang sử dụng phanh đỗ.',optionB:'Nhiệt độ nước làm mát quá mức cho phép.',optionC:'Cửa xe đang mở.',optionD:'',answer:'a',mandatory:false, status: 'active', imagePath: 'assets/images/Cau227.png'),

      // ================== CHƯƠNG 4 ==================
      Question(topicId:4,qnum:75,title:'Thế nào là động cơ 4 kỳ?',optionA:'Là loại động cơ: để hoàn thành một chu trình công tác của động cơ, pít tông thực hiện 2 (hai) hành trình, trong đó có một lần sinh công.',optionB:'Là loại động cơ: để hoàn thành một chu trình công tác của động cơ, pít tông thực hiện 4 (bốn) hành trình, trong đó có một lần sinh công.',optionC:'',optionD:'',answer:'b',mandatory:false, status: 'active'),
      Question(topicId:4,qnum:76,title:'Công dụng của hệ thống bôi trơn đối với động cơ ô tô?',optionA:'Cung cấp một lượng dầu bôi trơn đủ và sạch dưới áp suất nhất định đi bôi trơn cho các chi tiết của động cơ để giảm ma sát, giảm mài mòn, làm kín, làm sạch, làm mát và chống gỉ.',optionB:'Cung cấp một lượng nhiên liệu đầy đủ và sạch để cho động cơ ô tô hoạt động.',optionC:'Cả hai ý trên.',optionD:'',answer:'a',mandatory:false, status: 'active'),
      Question(topicId:4,qnum:77,title:'Niên hạn sử dụng của xe ô tô tải (tính bắt đầu từ năm sản xuất) không quá bao nhiêu năm?',optionA:'15 năm.',optionB:'20 năm.',optionC:'25 năm.',optionD:'',answer:'c',mandatory:false, status: 'active'),
      Question(topicId:4,qnum:78,title:'Niên hạn sử dụng của xe ô tô chở người trên 8 chỗ ngồi (không kể chỗ của người lái xe) tính bắt đầu từ năm sản xuất không quá bao nhiêu năm?',optionA:'5 năm.',optionB:'20 năm',optionC:'25 năm.',optionD:'',answer:'b',mandatory:false, status: 'active'),
      Question(topicId:4,qnum:79,title:'Hãy nêu công dụng của động cơ xe ô tô?',optionA:'Khi làm việc, nhiệt năng được biến đổi thành cơ năng làm trục khủy động cơ quay, truyền lực đến các bánh xe chủ động tạo ra chuyển động tịnh tiến cho xe ô tô.',optionB:'Khi làm việc, cơ năng được biến đổi thành nhiệt năng và truyền đến các bánh xe chủ động tạo ra chuyển động tịnh tiến cho xe ô tô.',optionC:'Cả hai ý trên.',optionD:'',answer:'a',mandatory:false, status: 'active'),
      Question(topicId:4,qnum:80,title:'Hãy nêu công dụng hệ thống truyền lực của xe ô tô?',optionA:'Dùng để truyền mô men quay từ động cơ tới các bánh xe chủ động của xe ô tô.',optionB:'Dùng để thay đổi hướng chuyển động hoặc giữ cho xe ô tô chuyển động ổn định theo hướng xác định.',optionC:'Dùng để làm giảm tốc độ, dừng chuyển động của xe ô tô.',optionD:'',answer:'a',mandatory:false, status: 'active'),

      // ================== CHƯƠNG 5 ==================
      Question(topicId:5,qnum:376,title:'Biển nào báo hiệu "Cửa chui"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau376.png'),
      Question(topicId:5,qnum:377,title:'Hai biển này có ý nghĩa như thế nào?',optionA:'Để chỉ nơi đường sắt giao vuông góc với đường bộ không có rào chắn.',optionB:'Để báo trước sắp đến vị trí giao cắt đường bộ với đường sắt cùng mức, không vuông góc và không có người gác, không có rào chắn.',optionC:'Nơi đường sắt giao nhau với đường bộ',optionD:'',answer:'a',mandatory:false, status: 'active', imagePath: 'assets/images/Cau377.png'),
      Question(topicId:5,qnum:378,title:'Biển nào báo hiệu "Nơi đường sắt giao vuông góc với đường bộ"?',optionA:'Biển 1.',optionB:'Biển 2',optionC:'Biển 3.',optionD:'Biển 1 và biển 2.',answer:'d',mandatory:false, status: 'active', imagePath: 'assets/images/Cau378.png'),
      Question(topicId:5,qnum:379,title:'Các biển này có ý nghĩa như thế nào?',optionA:'Nơi đường sắt giao nhau với đường bộ.',optionB:'Nơi đường sắt giao vuông góc với đường bộ.',optionC:'Để báo trước sắp đến vị trí đường sắt giao không vuông góc với đường bộ, không có người gác và không có rào chắn.',optionD:'',answer:'c',mandatory:false, status: 'active', imagePath: 'assets/images/Cau379.png'),
      Question(topicId:5,qnum:380,title:'Biển nào báo hiệu "Hết đoạn đường ưu tiên"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'c',mandatory:false, status: 'active', imagePath: 'assets/images/Cau380.png'),
      Question(topicId:5,qnum:381,title:'Biển nào báo hiệu, chỉ dẫn xe đi trên đường này được quyền ưu tiên qua nơi giao nhau?',optionA:'Biển 1 và biển 2.',optionB:'Biển 1 và biển 3.',optionC:'Biển 2 và biển 3',optionD:'Cả ba biển.',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau381.png'),
      Question(topicId:5,qnum:382,title:'Biển nào báo hiệu "Giao nhau với đường không ưu tiên"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'Biển 2 và biển 3.',answer:'a',mandatory:false, status: 'active', imagePath: 'assets/images/Cau382.png'),
      Question(topicId:5,qnum:383,title:'Biển nào báo hiệu "Giao nhau với đường ưu tiên"?',optionA:'Biển 1 và biển 3',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau383.png'),
      Question(topicId:5,qnum:384,title:'Biển nào báo hiệu "Đường bị thu hẹp"?',optionA:'Biển 1 và biển 2.',optionB:'Biển 1 và biển 3.',optionC:'Biển 2 và biển 3.',optionD:'Cả ba biển.',answer:'a',mandatory:false, status: 'active', imagePath: 'assets/images/Cau384.png'),
      Question(topicId:5,qnum:385,title:'Khi gặp biển nào, người lái xe phải giảm tốc độ, chú ý xe đi ngược chiều, xe đi ở phía đường bị hẹp phải nhường đường cho xe đi ngược chiều?',optionA:'Biển 1.',optionB:'Biển 1 và biển 3.',optionC:'Biển 2 và biển 3.',optionD:'Cả ba biển',answer:'c',mandatory:false, status: 'active', imagePath: 'assets/images/Cau385.png'),
      Question(topicId:5,qnum:386,title:'Biển nào báo hiệu "Giao nhau với đường ưu tiên"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'Cả ba biển.',answer:'c',mandatory:false, status: 'active', imagePath: 'assets/images/Cau386.png'),
      Question(topicId:5,qnum:387,title:'Biển nào báo hiệu "Đường giao nhau" của các tuyến đường cùng cấp?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'a',mandatory:false, status: 'active', imagePath: 'assets/images/Cau387.png'),
      Question(topicId:5,qnum:388,title:'Biển nào báo hiệu "Giao nhau với đường không ưu tiên"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau388.png'),
      Question(topicId:5,qnum:389,title:'Biển nào báo hiệu "Đường hai chiều"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'a',mandatory:false, status: 'active', imagePath: 'assets/images/Cau389.png'),
      Question(topicId:5,qnum:390,title:'Biển nào báo hiệu phải giảm tốc độ, nhường đường cho xe cơ giới đi ngược chiều qua đường hẹp?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau390.png'),
      Question(topicId:5,qnum:391,title:'Biển nào chỉ dẫn "Được ưu tiên qua đường hẹp"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'Biển 2 và biển 3.',answer:'c',mandatory:false, status: 'active', imagePath: 'assets/images/Cau391.png'),
      Question(topicId:5,qnum:392,title:'Biển nào báo hiệu "Đường đôi"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau392.png'),
      Question(topicId:5,qnum:393,title:'Biển nào báo hiệu "Đường đôi"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'c',mandatory:false, status: 'active', imagePath: 'assets/images/Cau393.png'),
      Question(topicId:5,qnum:394,title:'Biển nào báo hiệu "Kết thúc đường đôi"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'c',mandatory:false, status: 'active', imagePath: 'assets/images/Cau394.png'),
      Question(topicId:5,qnum:395,title:'Biển nào báo hiệu "Giao nhau với đường hai chiều"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'a',mandatory:false, status: 'active', imagePath: 'assets/images/Cau395.png'),
      Question(topicId:5,qnum:396,title:'Biển nào báo hiệu "Đường hai chiều"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau396.png'),
      Question(topicId:5,qnum:397,title:'Biển nào báo hiệu "Giao nhau với đường hai chiều"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau397.png'),
      Question(topicId:5,qnum:398,title:'Biển nào báo hiệu "Chú ý chướng ngại vật"?',optionA:'Biển 1.',optionB:'Biển 2 và biển 3',optionC:'Cả ba biển.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau398.png'),
      Question(topicId:5,qnum:399,title:'Biển nào chỉ dẫn cho người tham gia giao thông biết vị trí và khoảng cách có làn đường cứu nạn hay làn thoát xe khẩn cấp?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Cả hai biển.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau399.png'),
      Question(topicId:5,qnum:400,title:'Biển nào báo hiệu "Đường hầm"?',optionA:'Cả ba biển.',optionB:'Biển 2.',optionC:'Biển 2 và biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau400.png'),
      Question(topicId:5,qnum:401,title:'Biển nào dưới đây là biển "Cầu hẹp"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau401.png'),
      Question(topicId:5,qnum:402,title:'Biển nào dưới đây là biển "Cầu quay - cầu cất"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'c',mandatory:false, status: 'active', imagePath: 'assets/images/Cau402.png'),
      Question(topicId:5,qnum:403,title:'Biển nào dưới đây là biển "Kè, vực sâu phía trước"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'a',mandatory:false, status: 'active', imagePath: 'assets/images/Cau403.png'),
      Question(topicId:5,qnum:404,title:'Biển nào sau đây là biển "Kè, vực sâu bên đường phía bên trái"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'Biển 1 và biển 2.',answer:'c',mandatory:false, status: 'active', imagePath: 'assets/images/Cau404.png'),
      Question(topicId:5,qnum:405,title:'Biển nào sau đây là biển "Kè, vực sâu bên đường phía bên phải"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau405.png'),
      Question(topicId:5,qnum:406,title:'Biển nào sau đây là biển "Đường trơn"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau406.png'),
      Question(topicId:5,qnum:407,title:'Biển nào sau đây là biển "Lề đường nguy hiểm"?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau407.png'),
      Question(topicId:5,qnum:408,title:'Biển nào sau đây báo trước gần tới đoạn đường đang tiến hành thi công sửa chữa?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'Không biển nào.',answer:'a',mandatory:false, status: 'active', imagePath: 'assets/images/Cau408.png'),
      Question(topicId:5,qnum:409,title:'Biển nào sau đây cảnh báo nguy hiểm đoạn đường thường xảy ra tai nạn?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau409.png'),
      Question(topicId:5,qnum:410,title:'Biển nào dưới đây báo hiệu đoạn đường hay xảy ra ùn tắc giao thông?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'Biển 3.',optionD:'Cả ba biển.',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau410.png'),
      Question(topicId:5,qnum:411,title:'Gặp biển nào người tham gia giao thông phải đi chậm và thận trọng đề phòng khả năng xuất hiện và di chuyển bất ngờ của trẻ em trên mặt đường?',optionA:'Biển 1.',optionB:'Biển 2.',optionC:'',optionD:'',answer:'b',mandatory:false, status: 'active', imagePath: 'assets/images/Cau411.png'),
    ];

    for (var q in demoQuestions) {
      await dbInstance.insert(
        'questions',
        q.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  /// Lấy quiz random theo topic
  Future<List<Question>> getRandomQuiz({int limit = 10, required int topicId}) async {
    final dbInstance = await db;
    final List<Map<String, dynamic>> maps = await dbInstance.query(
      'questions',
      where: 'topic_id = ?',
      whereArgs: [topicId],
      orderBy: 'RANDOM()',
      limit: limit,
    );
    return List.generate(maps.length, (i) => Question.fromMap(maps[i]));
  }

  /// Lấy tất cả câu hỏi theo topic
  Future<List<Question>> getQuestionsByTopic(int topicId) async {
    final dbInstance = await db;
    final List<Map<String, dynamic>> maps = await dbInstance.query(
      'questions',
      where: 'topic_id = ?',
      whereArgs: [topicId],
    );
    return List.generate(maps.length, (i) => Question.fromMap(maps[i]));
  }

  /// Lấy toàn bộ câu hỏi (để test DB có dữ liệu chưa)
  Future<List<Question>> getAllQuestions() async {
    final dbInstance = await db;
    final List<Map<String, dynamic>> maps = await dbInstance.query('questions');
    return List.generate(maps.length, (i) => Question.fromMap(maps[i]));
  }

  /// Lấy câu hỏi để thi
  Future<List<Question>> getRandomExamQuestions({int limit = 25, required bool includeMandatory}) async {
    final dbInstance = await db;
    final List<Question> mandatoryQuestions = await getQuestionsByMandatory(true);
    final int mandatoryCount = mandatoryQuestions.length;
    final int remainingCount = limit - mandatoryCount;

    // Lấy các câu hỏi không bắt buộc
    final List<Map<String, dynamic>> nonMandatoryMaps = await dbInstance.query(
      'questions',
      where: 'mandatory = ?',
      whereArgs: [0],
      orderBy: 'RANDOM()',
      limit: remainingCount,
    );

    final List<Question> nonMandatoryQuestions = List.generate(
      nonMandatoryMaps.length,
          (i) => Question.fromMap(nonMandatoryMaps[i]),
    );

    // Kết hợp các câu hỏi bắt buộc và không bắt buộc
    List<Question> examQuestions = [];
    if (includeMandatory) {
      examQuestions.addAll(mandatoryQuestions);
    }
    examQuestions.addAll(nonMandatoryQuestions);

    // Trộn lẫn danh sách câu hỏi để đảm bảo thứ tự ngẫu nhiên
    examQuestions.shuffle();

    return examQuestions;
  }

  /// Lấy câu hỏi bắt buộc (câu hỏi điểm liệt)
  Future<List<Question>> getQuestionsByMandatory(bool isMandatory) async {
    final dbInstance = await db;
    final List<Map<String, dynamic>> maps = await dbInstance.query(
      'questions',
      where: 'mandatory = ?',
      whereArgs: [isMandatory ? 1 : 0],
    );
    return List.generate(maps.length, (i) => Question.fromMap(maps[i]));
  }

  /// Lưu lịch sử bài thi và trả về ID
  Future<int> insertExamHistory({
    required int totalQuestions,
    required int correctAnswers,
  }) async {
    final dbInstance = await db;
    final Map<String, dynamic> history = {
      'total_questions': totalQuestions,
      'correct_answers': correctAnswers,
      'timestamp': DateTime.now().toIso8601String(),
    };
    return await dbInstance.insert(
      'exam_history',
      history,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Cập nhật số câu trả lời đúng của lịch sử bài thi
  Future<void> updateExamHistory({
    required int historyId,
    required int correctAnswers,
  }) async {
    final dbInstance = await db;
    await dbInstance.update(
      'exam_history',
      {'correct_answers': correctAnswers},
      where: 'id = ?',
      whereArgs: [historyId],
    );
  }

  /// Lưu từng câu trả lời của bài thi
  Future<void> insertExamAnswers({
    required int examHistoryId,
    required int questionId,
    required String userAnswer,
    required bool isCorrect,
  }) async {
    final dbInstance = await db;
    final Map<String, dynamic> answer = {
      'exam_history_id': examHistoryId,
      'question_id': questionId,
      'user_answer': userAnswer,
      'is_correct': isCorrect ? 1 : 0,
    };
    await dbInstance.insert(
      'exam_answers',
      answer,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Lấy toàn bộ lịch sử bài thi
  Future<List<Map<String, dynamic>>> getExamHistory() async {
    final dbInstance = await db;
    return await dbInstance.query('exam_history', orderBy: 'timestamp DESC');
  }

  /// Lấy chi tiết các câu trả lời của một bài thi cụ thể
  Future<List<Map<String, dynamic>>> getExamAnswers(int historyId) async {
    final dbInstance = await db;
    return await dbInstance.query(
      'exam_answers',
      where: 'exam_history_id = ?',
      whereArgs: [historyId],
    );
  }
}