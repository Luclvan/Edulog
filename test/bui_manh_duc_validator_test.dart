import 'package:flutter_test/flutter_test.dart';

class ExamSubjectItem {
  final String id;
  final bool isRegistered;
  final DateTime examTime;
  final DateTime? examEndTime;

  ExamSubjectItem({
    required this.id,
    required this.isRegistered,
    required this.examTime,
    this.examEndTime,
  });
}

class BuiManhDucValidator {
  static final List<String> _maliciousSymbols = ['<', '>', ';', '{', '}', '\\'];
  static final RegExp _subjectNamePattern = RegExp(
    r'^[a-zA-ZÀ-ỹ0-9\s\-_,.()]+$',
  );
  static final RegExp _semesterSchemaPattern = RegExp(r'^HK[1-3]-\d{4}$');
  static final RegExp _fullNamePattern = RegExp(r'^[a-zA-ZÀ-ỹ\s]+$');
  static final RegExp _phoneVNPattern = RegExp(r'^(03|05|07|08|09)\d{8}$');
  static final RegExp _emailFormatPattern = RegExp(
    r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$',
  );
  static final RegExp _googleDrivePattern = RegExp(
    r'^https:\/\/drive\.google\.com\/(file\/d\/|drive\/folders\/)',
  );
  static final RegExp _directFilePattern = RegExp(
    r'^https:\/\/.+\.(jpg|jpeg|png|pdf)$',
    caseSensitive: false,
  );

  // 1.1. Tên môn học (12E1 - 12E5)
  static String? validateSubjectName(
    String? value, {
    List<String> existingSubjects = const [],
  }) {
    if (value == null || value.trim().isEmpty) {
      return "Tên môn học không được để trống";
    }
    if (value.length < 3) {
      return "Tên môn học phải từ 3 ký tự trở lên";
    }
    if (value.length > 100) {
      return "Tên môn học không được vượt quá 100 ký tự";
    }
    if (value.startsWith(' ') || value.endsWith(' ') || value.contains('  ')) {
      return "Tên môn học chứa ký tự không hợp lệ";
    }
    for (final symbol in _maliciousSymbols) {
      if (value.contains(symbol)) {
        return "Tên môn học chứa ký tự không hợp lệ";
      }
    }
    if (!_subjectNamePattern.hasMatch(value)) {
      return "Tên môn học chứa ký tự không hợp lệ";
    }
    if (existingSubjects.contains(value.trim())) {
      return "Môn học này đã tồn tại trong học kỳ";
    }
    return null;
  }

  // 1.2. Mã môn học (13E1 - 13E5)
  static String? validateSubjectCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Mã môn học không được để trống";
    }
    if (value.length < 5 || value.length > 10) {
      return "Mã môn học phải từ 5 đến 10 ký tự";
    }
    if (!RegExp(r'^[A-Z0-9]+$').hasMatch(value)) {
      return "Mã môn học chỉ gồm chữ in hoa và chữ số, không chứa khoảng trắng";
    }
    final leadingLettersMatch = RegExp(r'^([A-Z]+)').firstMatch(value);
    if (leadingLettersMatch == null) {
      return "Mã bộ môn/khoa không hợp lệ";
    }
    final letters = leadingLettersMatch.group(1)!;
    if (letters.length < 2) {
      return "Mã bộ môn/khoa không hợp lệ";
    }
    if (letters == value) {
      return "Mã môn học phải kết thúc bằng các chữ số";
    }
    if (letters.length > 4) {
      return "Mã bộ môn/khoa không hợp lệ";
    }
    final suffix = value.substring(letters.length);
    if (!RegExp(r'^[0-9]+$').hasMatch(suffix) ||
        suffix.length < 3 ||
        suffix.length > 6) {
      return "Mã môn học phải kết thúc bằng các chữ số";
    }
    return null;
  }

  // 1.3. Học kỳ (14E1 - 14E2)
  static String? validateSemester(
    String? value, {
    List<String>? allowedSemesters,
  }) {
    if (value == null || value.trim().isEmpty) {
      return "Vui lòng chọn học kỳ áp dụng";
    }
    final trimmed = value.trim();
    if (!_semesterSchemaPattern.hasMatch(trimmed)) {
      return "Học kỳ được chọn không hợp lệ trong hệ thống";
    }
    if (allowedSemesters != null && !allowedSemesters.contains(trimmed)) {
      return "Học kỳ được chọn không hợp lệ trong hệ thống";
    }
    return null;
  }

  // 2.1. Họ và tên (15E1 - 15E4)
  static String? validateFullName(String? value, {String? accountFullName}) {
    if (value == null || value.trim().isEmpty) {
      return "Họ và tên không được để trống";
    }
    final trimmed = value.trim();
    if (!_fullNamePattern.hasMatch(trimmed)) {
      return "Họ và tên không được chứa chữ số hoặc ký tự đặc biệt";
    }
    if (trimmed.length < 2 || trimmed.length > 50) {
      return "Họ và tên sinh viên phải từ 2 đến 50 ký tự";
    }
    if (accountFullName != null && accountFullName.trim().isNotEmpty) {
      if (trimmed.toLowerCase() != accountFullName.trim().toLowerCase()) {
        return "Họ và tên không khớp với thông tin sinh viên đăng nhập";
      }
    }
    return null;
  }

  // 2.2. Số điện thoại (16E1 - 16E4)
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Số điện thoại không được để trống";
    }
    final trimmed = value.trim();
    if (!RegExp(r'^[0-9]+$').hasMatch(trimmed)) {
      return "Số điện thoại chỉ được chứa các chữ số";
    }
    if (trimmed.length != 10) {
      return "Số điện thoại phải gồm đúng 10 chữ số";
    }
    if (!_phoneVNPattern.hasMatch(trimmed)) {
      return "Số điện thoại không hợp lệ";
    }
    return null;
  }

  // 2.3. Email (17E1 - 17E4)
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Email không được để trống";
    }
    if (value.contains(' ')) {
      return "Email không được chứa khoảng trắng";
    }
    final trimmed = value.trim();
    if (!_emailFormatPattern.hasMatch(trimmed)) {
      return "Định dạng email không hợp lệ";
    }
    final lower = trimmed.toLowerCase();
    if (!lower.endsWith('@e.tlu.edu.vn') && !lower.endsWith('@tlu.edu.vn')) {
      return "Vui lòng sử dụng email trường (@e.tlu.edu.vn)";
    }
    return null;
  }

  // 2.4. Lý do vắng thi (18E1 - 18E3)
  static String? validateReason(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Vui lòng nhập lý do xin vắng thi";
    }
    final trimmed = value.trim();
    if (trimmed.length < 10) {
      return "Lý do xin vắng thi phải từ 10 ký tự trở lên";
    }
    if (trimmed.length > 500) {
      return "Lý do xin vắng thi không được vượt quá 500 ký tự";
    }
    return null;
  }

  // 2.5. Tài liệu minh chứng (19E1 - 19E5)
  static String? validateProofUrl(String? value, {bool isPublic = true}) {
    if (value == null || value.trim().isEmpty) {
      return "Bắt buộc cung cấp đường dẫn tài liệu minh chứng";
    }
    if (value.contains(' ')) {
      return "Đường dẫn không được chứa khoảng trắng";
    }
    final trimmed = value.trim();
    if (!trimmed.startsWith('https://')) {
      return "Đường dẫn minh chứng phải bắt đầu bằng https://";
    }
    final isGoogleDrive = _googleDrivePattern.hasMatch(trimmed);
    final isDirectFile = _directFilePattern.hasMatch(trimmed);
    if (!isGoogleDrive && !isDirectFile) {
      return "Đường dẫn minh chứng phải là link Google Drive hoặc tệp ảnh/PDF trực tiếp";
    }
    if (!isPublic) {
      return "Tài liệu minh chứng chưa được mở quyền xem (Anyone with the link can view)";
    }
    return null;
  }

  // 2.6. Môn học vắng thi (20E1 - 20E4)
  static String? validateSubjectSelection(
    ExamSubjectItem? subject, {
    DateTime? now,
    bool hasPendingRequest = false,
  }) {
    if (subject == null) {
      return "Vui lòng chọn môn học xin vắng thi";
    }
    if (!subject.isRegistered) {
      return "Bạn không thuộc danh sách dự thi của môn học này";
    }
    final currentTime = now ?? DateTime.now();
    final examEndTime =
        subject.examEndTime ?? subject.examTime.add(const Duration(hours: 2));
    if (currentTime.isAfter(examEndTime)) {
      final diff = currentTime.difference(examEndTime);
      if (diff.inHours >= 48) {
        return "Đã hết thời hạn nộp đơn xin vắng thi cho môn học này (quá 48 giờ kể từ ca thi)";
      }
    }
    if (hasPendingRequest) {
      return "Bạn đã gửi đơn xin vắng thi cho môn này và đang chờ duyệt";
    }
    return null;
  }
}

void main() {
  // 1.1. TÊN MÔN HỌC
  group('validateSubjectName – Kiểm thử Tên môn học', () {
    test('12E2 – Tên môn học để trống hoặc null', () {
      expect(
        BuiManhDucValidator.validateSubjectName(''),
        'Tên môn học không được để trống',
      );
    });
    test('12E3 – Độ dài nhỏ hơn 3 ký tự', () {
      expect(
        BuiManhDucValidator.validateSubjectName('KT'),
        'Tên môn học phải từ 3 ký tự trở lên',
      );
    });
    test('12E4 – Độ dài vượt quá 100 ký tự', () {
      expect(
        BuiManhDucValidator.validateSubjectName('A' * 101),
        'Tên môn học không được vượt quá 100 ký tự',
      );
    });
    test('12E5 – Chứa ký tự đặc biệt hoặc khoảng trắng thừa', () {
      expect(
        BuiManhDucValidator.validateSubjectName('<script>Test</script>'),
        'Tên môn học chứa ký tự không hợp lệ',
      );
    });
    test('12E1 – Tên môn học đã tồn tại trong học kỳ', () {
      expect(
        BuiManhDucValidator.validateSubjectName(
          'Kiểm thử phần mềm',
          existingSubjects: ['Kiểm thử phần mềm'],
        ),
        'Môn học này đã tồn tại trong học kỳ',
      );
    });
    test('Hợp lệ – Tên môn học đúng chuẩn và duy nhất', () {
      expect(
        BuiManhDucValidator.validateSubjectName('Kiểm thử và Đảm bảo CLPM'),
        isNull,
      );
    });
  });

  // 1.2. MÃ MÔN HỌC
  group('validateSubjectCode – Kiểm thử Mã môn học', () {
    test('13E1 – Mã môn học để trống', () {
      expect(
        BuiManhDucValidator.validateSubjectCode(''),
        'Mã môn học không được để trống',
      );
    });
    test('13E2 – Độ dài ngoài khoảng 5 đến 10 ký tự', () {
      expect(
        BuiManhDucValidator.validateSubjectCode('CS01'),
        'Mã môn học phải từ 5 đến 10 ký tự',
      );
    });
    test('13E5 – Chứa khoảng trắng, chữ thường hoặc ký tự đặc biệt', () {
      expect(
        BuiManhDucValidator.validateSubjectCode('CSE 3134'),
        'Mã môn học chỉ gồm chữ in hoa và chữ số, không chứa khoảng trắng',
      );
    });
    test('13E3 – Tiền tố mã bộ môn/khoa không hợp lệ', () {
      expect(
        BuiManhDucValidator.validateSubjectCode('C1234'),
        'Mã bộ môn/khoa không hợp lệ',
      );
    });
    test('13E4 – Phần định danh phía sau không phải là chữ số', () {
      expect(
        BuiManhDucValidator.validateSubjectCode('CSEABC'),
        'Mã môn học phải kết thúc bằng các chữ số',
      );
    });
    test('Hợp lệ – Mã môn học đúng cấu trúc chuẩn', () {
      expect(BuiManhDucValidator.validateSubjectCode('CSE3134'), isNull);
    });
  });

  // 1.3. HỌC KỲ
  group('validateSemester – Kiểm thử Học kỳ', () {
    test('14E1 – Chưa chọn học kỳ hoặc giá trị null', () {
      expect(
        BuiManhDucValidator.validateSemester(null),
        'Vui lòng chọn học kỳ áp dụng',
      );
    });
    test('14E2 – Học kỳ không thuộc danh mục hệ thống định nghĩa', () {
      expect(
        BuiManhDucValidator.validateSemester(
          'HK3-2029',
          allowedSemesters: ['HK1-2025', 'HK2-2025'],
        ),
        'Học kỳ được chọn không hợp lệ trong hệ thống',
      );
    });
    test('Hợp lệ – Học kỳ thuộc danh mục hợp lệ', () {
      expect(
        BuiManhDucValidator.validateSemester(
          'HK1-2025',
          allowedSemesters: ['HK1-2025', 'HK2-2025'],
        ),
        isNull,
      );
    });
  });

  // 2.1. HỌ VÀ TÊN
  group('validateFullName – Kiểm thử Họ và tên', () {
    test('15E1 – Họ và tên để trống', () {
      expect(
        BuiManhDucValidator.validateFullName(''),
        'Họ và tên không được để trống',
      );
    });
    test('15E3 – Họ và tên chứa chữ số hoặc ký tự đặc biệt', () {
      expect(
        BuiManhDucValidator.validateFullName('Bùi Mạnh Đức 123'),
        'Họ và tên không được chứa chữ số hoặc ký tự đặc biệt',
      );
    });
    test('15E2 – Độ dài ngoài khoảng 2 đến 50 ký tự', () {
      expect(
        BuiManhDucValidator.validateFullName('Đ'),
        'Họ và tên sinh viên phải từ 2 đến 50 ký tự',
      );
    });
    test('15E4 – Họ và tên không khớp tài khoản đăng nhập', () {
      expect(
        BuiManhDucValidator.validateFullName(
          'Lê Văn Lực',
          accountFullName: 'Bùi Mạnh Đức',
        ),
        'Họ và tên không khớp với thông tin sinh viên đăng nhập',
      );
    });
    test('Hợp lệ – Họ và tên đúng chuẩn và khớp tài khoản', () {
      expect(
        BuiManhDucValidator.validateFullName(
          'Bùi Mạnh Đức',
          accountFullName: 'Bùi Mạnh Đức',
        ),
        isNull,
      );
    });
  });

  // 2.2. SỐ ĐIỆN THOẠI
  group('validatePhone – Kiểm thử Số điện thoại', () {
    test('16E1 – Số điện thoại để trống', () {
      expect(
        BuiManhDucValidator.validatePhone(''),
        'Số điện thoại không được để trống',
      );
    });
    test('16E4 – Chứa chữ cái, khoảng trắng hoặc ký tự đặc biệt', () {
      expect(
        BuiManhDucValidator.validatePhone('098711705a'),
        'Số điện thoại chỉ được chứa các chữ số',
      );
    });
    test('16E2 – Độ dài khác 10 chữ số', () {
      expect(
        BuiManhDucValidator.validatePhone('098711705'),
        'Số điện thoại phải gồm đúng 10 chữ số',
      );
    });
    test('16E3 – Không bắt đầu bằng số 0 hoặc sai đầu số mạng VN', () {
      expect(
        BuiManhDucValidator.validatePhone('0243117058'),
        'Số điện thoại không hợp lệ',
      );
    });
    test('Hợp lệ – Số điện thoại di động Việt Nam đúng chuẩn', () {
      expect(BuiManhDucValidator.validatePhone('0987117058'), isNull);
    });
  });

  // 2.3. EMAIL
  group('validateEmail – Kiểm thử Email', () {
    test('17E1 – Email để trống', () {
      expect(
        BuiManhDucValidator.validateEmail(''),
        'Email không được để trống',
      );
    });
    test('17E4 – Email chứa khoảng trắng', () {
      expect(
        BuiManhDucValidator.validateEmail('duc 2351170583@e.tlu.edu.vn'),
        'Email không được chứa khoảng trắng',
      );
    });
    test('17E2 – Sai định dạng email tiêu chuẩn', () {
      expect(
        BuiManhDucValidator.validateEmail('duc.2351170583e.tlu.edu.vn'),
        'Định dạng email không hợp lệ',
      );
    });
    test('17E3 – Không thuộc tên miền trường ĐH Thủy Lợi', () {
      expect(
        BuiManhDucValidator.validateEmail('buimanhduc@gmail.com'),
        'Vui lòng sử dụng email trường (@e.tlu.edu.vn)',
      );
    });
    test('Hợp lệ – Email trường ĐH Thủy Lợi đúng chuẩn', () {
      expect(
        BuiManhDucValidator.validateEmail('duc.2351170583@e.tlu.edu.vn'),
        isNull,
      );
    });
  });

  // 2.4. LÝ DO VẮNG THI
  group('validateReason – Kiểm thử Lý do vắng thi', () {
    test('18E1 – Lý do để trống hoặc chỉ chứa khoảng trắng', () {
      expect(
        BuiManhDucValidator.validateReason('   '),
        'Vui lòng nhập lý do xin vắng thi',
      );
    });
    test('18E2 – Độ dài dưới 10 ký tự', () {
      expect(
        BuiManhDucValidator.validateReason('Em bị ốm'),
        'Lý do xin vắng thi phải từ 10 ký tự trở lên',
      );
    });
    test('18E3 – Độ dài vượt quá 500 ký tự', () {
      expect(
        BuiManhDucValidator.validateReason('A' * 501),
        'Lý do xin vắng thi không được vượt quá 500 ký tự',
      );
    });
    test('Hợp lệ – Lý do vắng thi hợp lệ từ 10 đến 500 ký tự', () {
      expect(
        BuiManhDucValidator.validateReason(
          'Em bị sốt xuất huyết phải nhập viện điều trị nội trú.',
        ),
        isNull,
      );
    });
  });

  // 2.5. TÀI LIỆU MINH CHỨNG
  group('validateProofUrl – Kiểm thử Tài liệu minh chứng', () {
    test('19E1 – Đường dẫn minh chứng để trống', () {
      expect(
        BuiManhDucValidator.validateProofUrl(''),
        'Bắt buộc cung cấp đường dẫn tài liệu minh chứng',
      );
    });
    test('19E4 – Đường dẫn chứa khoảng trắng', () {
      expect(
        BuiManhDucValidator.validateProofUrl(
          'https://drive.google.com/file/d/12 3/view',
        ),
        'Đường dẫn không được chứa khoảng trắng',
      );
    });
    test('19E2 – Đường dẫn không bắt đầu bằng https://', () {
      expect(
        BuiManhDucValidator.validateProofUrl(
          'http://drive.google.com/file/d/123/view',
        ),
        'Đường dẫn minh chứng phải bắt đầu bằng https://',
      );
    });
    test('19E3 – Không thuộc Google Drive hoặc tệp ảnh/PDF trực tiếp', () {
      expect(
        BuiManhDucValidator.validateProofUrl(
          'https://facebook.com/minhchung.html',
        ),
        'Đường dẫn minh chứng phải là link Google Drive hoặc tệp ảnh/PDF trực tiếp',
      );
    });
    test('19E5 – Tài liệu Google Drive bị khóa quyền riêng tư', () {
      expect(
        BuiManhDucValidator.validateProofUrl(
          'https://drive.google.com/file/d/123/view',
          isPublic: false,
        ),
        'Tài liệu minh chứng chưa được mở quyền xem (Anyone with the link can view)',
      );
    });
    test('Hợp lệ – Đường dẫn minh chứng hợp lệ và mở quyền xem công khai', () {
      expect(
        BuiManhDucValidator.validateProofUrl(
          'https://drive.google.com/file/d/1aBcDeFg/view',
        ),
        isNull,
      );
    });
  });

  // 2.6. MÔN HỌC VẮNG THI
  group('validateSubjectSelection – Kiểm thử Môn học vắng thi', () {
    final examTime = DateTime(2026, 10, 15, 8, 0);
    final examEndTime = DateTime(2026, 10, 15, 10, 0);

    test('20E1 – Chưa chọn môn học xin vắng thi', () {
      expect(
        BuiManhDucValidator.validateSubjectSelection(null),
        'Vui lòng chọn môn học xin vắng thi',
      );
    });
    test('20E2 – Sinh viên không thuộc danh sách dự thi của môn học', () {
      final sub = ExamSubjectItem(
        id: 'CSE3134',
        isRegistered: false,
        examTime: examTime,
        examEndTime: examEndTime,
      );
      expect(
        BuiManhDucValidator.validateSubjectSelection(sub),
        'Bạn không thuộc danh sách dự thi của môn học này',
      );
    });
    test('20E3 – Nộp đơn quá thời hạn 48 giờ kể từ ca thi', () {
      final sub = ExamSubjectItem(
        id: 'CSE3134',
        isRegistered: true,
        examTime: examTime,
        examEndTime: examEndTime,
      );
      expect(
        BuiManhDucValidator.validateSubjectSelection(
          sub,
          now: examEndTime.add(const Duration(hours: 50)),
        ),
        'Đã hết thời hạn nộp đơn xin vắng thi cho môn học này (quá 48 giờ kể từ ca thi)',
      );
    });
    test('20E4 – Đã có đơn xin vắng thi cho môn này đang chờ duyệt', () {
      final sub = ExamSubjectItem(
        id: 'CSE3134',
        isRegistered: true,
        examTime: examTime,
        examEndTime: examEndTime,
      );
      expect(
        BuiManhDucValidator.validateSubjectSelection(
          sub,
          now: examTime,
          hasPendingRequest: true,
        ),
        'Bạn đã gửi đơn xin vắng thi cho môn này và đang chờ duyệt',
      );
    });
    test('Hợp lệ – Môn học hợp lệ, đúng hạn và không trùng đơn', () {
      final sub = ExamSubjectItem(
        id: 'CSE3134',
        isRegistered: true,
        examTime: examTime,
        examEndTime: examEndTime,
      );
      expect(
        BuiManhDucValidator.validateSubjectSelection(
          sub,
          now: examTime,
          hasPendingRequest: false,
        ),
        isNull,
      );
    });
  });
}
