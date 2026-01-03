import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // DebugView 활성화 (디버그 모드에서만)
  if (kDebugMode) {
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
  }
  
  runApp(const FirebaseAnalyticsDemoApp());
}

class FirebaseAnalyticsDemoApp extends StatelessWidget {
  const FirebaseAnalyticsDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Analytics 데모',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const AnalyticsDemoHomePage(),
    );
  }
}

class AnalyticsDemoHomePage extends StatefulWidget {
  const AnalyticsDemoHomePage({super.key});

  @override
  State<AnalyticsDemoHomePage> createState() => _AnalyticsDemoHomePageState();
}

class _AnalyticsDemoHomePageState extends State<AnalyticsDemoHomePage> {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  bool _isLoggedIn = false;
  String _userName = '';
  int _productViews = 0;
  int _purchases = 0;

  // 로그인 이벤트 -> 사용자 로그인이 이뤄지는 함수 예시
  Future<void> _loginUser() async {
    setState(() {
      _isLoggedIn = true;
      _userName = '학생${DateTime.now().millisecondsSinceEpoch % 1000}';
    });

    // Firebase Analytics에 로그인 이벤트 전송
    await _analytics.logLogin(loginMethod: 'email');
    
    // 사용자 속성 설정 -> 로그인이 진행될 때 firebase analytics에 사용자 속성 추가
    await _analytics.setUserId(id: _userName);
    await _analytics.setUserProperty(name: 'user_type', value: 'student');
    await _analytics.setUserProperty(name: 'course', value: 'flutter');
    await _analytics.setUserProperty(name: 'age', value: '19');
    await _analytics.setUserProperty(name: 'gender', value: 'm');

    _showSnackBar('로그인 완료! Firebase Analytics에 로그인 이벤트가 전송되었습니다.');
  }

  // 로그아웃 이벤트 -> 사용자 로그아웃이 이뤄지는 함수 예시
  Future<void> _logoutUser() async {
    setState(() {
      _isLoggedIn = false;
      _userName = '';
    });

    // Firebase Analytics에 로그아웃 커스텀 이벤트 전송
    await _analytics.logEvent(name: 'logout',);
    
    _showSnackBar('로그아웃 완료! Firebase Analytics에 로그아웃 이벤트가 전송되었습니다.');
  }

  // 상품 조회 이벤트 -> 사용자가 커머스 내 상품 상세에 진입 했을 때 커스텀 이벤트 전송
  Future<void> _viewProduct(String productName) async {
    setState(() {
      _productViews++;
    });

    // Firebase Analytics에 상품 조회 커스텀 이벤트 전송
    await _analytics.logEvent(
      name: 'view_item',
      parameters: {
        'item_id': productName,
        'item_category': 'flutter_course',
        'value': 100.0,
        'currency': 'KRW',
      },
    );

    _showSnackBar('상품 조회 이벤트 전송: $productName');
  }

  // 구매 이벤트
  Future<void> _purchaseProduct(String productName, double price) async {
    setState(() {
      _purchases++;
    });

    // Firebase Analytics에 구매 이벤트 전송
    // 하기 매개변수들은 필수값이 아니며, logPurchase에서 제공하는 변수들을 필요하에 지정하여 사용합니다.
    await _analytics.logPurchase(
      value: price,
      currency: 'KRW',
      transactionId: 'txn_${DateTime.now().millisecondsSinceEpoch}',
      items: [
        AnalyticsEventItem(
          itemId: productName,
          itemName: productName,
          itemCategory: 'flutter_course',
          quantity: 1,
          price: price,
        ),
      ],
    );

    _showSnackBar('구매 이벤트 전송: $productName (₩${price.toInt()})');
  }

  // 커스텀 이벤트 
  // parameter 지정의 경우 필수값이 아니며, 사용자 필요하에 이름-값 형식에 맞추어 사용합니다.
  Future<void> _sendCustomEvent() async {
    await _analytics.logEvent(
      name: 'custom_flutter_event',
      parameters: {
        'event_type': 'student_activity',
        'course_progress': 75,
        'study_time': 120,
        'platform': 'mobile',
      },
    );

    _showSnackBar('커스텀 이벤트 전송: custom_flutter_event');
  }

  // 화면 조회 이벤트
  Future<void> _logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
    _showSnackBar('화면 조회 이벤트 전송: $screenName');
  }


  // 스낵바 공통 함수
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Analytics 데모'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 사용자 상태 표시
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '사용자 상태',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text('로그인 상태: ${_isLoggedIn ? "로그인됨" : "로그아웃됨"}'),
                    if (_isLoggedIn) Text('사용자명: $_userName'),
                    Text('상품 조회 수: $_productViews'),
                    Text('구매 수: $_purchases'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // 인증 이벤트
            Text(
              '1. 인증 이벤트',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoggedIn ? null : _loginUser,
                    child: const Text('로그인'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoggedIn ? _logoutUser : null,
                    child: const Text('로그아웃'),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // 전자상거래 이벤트
            Text(
              '2. 전자상거래 이벤트',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton(
                  onPressed: () => _viewProduct('Flutter 기초 강의'),
                  child: const Text('상품 조회'),
                ),
                ElevatedButton(
                  onPressed: () => _purchaseProduct('Flutter 기초 강의', 50000),
                  child: const Text('구매 (₩50,000)'),
                ),
                ElevatedButton(
                  onPressed: () => _viewProduct('Firebase 연동 강의'),
                  child: const Text('상품 조회 2'),
                ),
                ElevatedButton(
                  onPressed: () => _purchaseProduct('Firebase 연동 강의', 80000),
                  child: const Text('구매 (₩80,000)'),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // 커스텀 이벤트
            Text(
              '3. 커스텀 이벤트',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _sendCustomEvent,
              child: const Text('커스텀 이벤트 전송'),
            ),
            
            const SizedBox(height: 20),
            
            // 화면 조회 이벤트
            Text(
              '4. 화면 조회 이벤트',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton(
                  onPressed: () => _logScreenView('home_screen'),
                  child: const Text('홈 화면'),
                ),
                ElevatedButton(
                  onPressed: () => _logScreenView('course_screen'),
                  child: const Text('강의 화면'),
                ),
                ElevatedButton(
                  onPressed: () => _logScreenView('profile_screen'),
                  child: const Text('프로필 화면'),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Firebase Console 안내
            Card(
              color: Colors.amber[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.amber[700]),
                        const SizedBox(width: 8),
                        Text(
                          'Firebase Console에서 확인하기',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.amber[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. Firebase Console (https://console.firebase.google.com) 접속\n'
                      '2. 프로젝트 선택\n'
                      '3. Analytics > Events 메뉴에서 이벤트 확인\n'
                      '4. 실시간으로 이벤트가 전송되는 것을 확인할 수 있습니다!',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // DebugView 안내
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.bug_report, color: Colors.blue[700]),
                        const SizedBox(width: 8),
                        Text(
                          'DebugView로 실시간 확인하기',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. Firebase Console > Analytics > DebugView 메뉴\n'
                      '2. 디바이스에서 앱을 실행 중인 상태에서 확인\n'
                      '3. 이벤트가 실시간으로 표시됩니다!\n'
                      '4. 각 이벤트의 매개변수도 상세히 볼 수 있습니다',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}