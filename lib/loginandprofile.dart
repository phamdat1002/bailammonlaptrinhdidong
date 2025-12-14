import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ---------------------------------------------------------------------------
// 1. MAIN APP ENTRY POINT
// ---------------------------------------------------------------------------
void main() {
  runApp(const LoginandProfile());
}

class LoginandProfile extends StatefulWidget {
  const LoginandProfile({super.key});

  @override
  State<LoginandProfile> createState() => _LoginandProfileState();
}

class _LoginandProfileState extends State<LoginandProfile> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Login & Profile Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. MODELS (DATA LAYER)
// ---------------------------------------------------------------------------

class UserProfile {
  final int id;
  final String firstName;
  final String lastName;
  final int age;
  final String gender;
  final String email;
  final String phone;
  final String username;
  final String birthDate;
  final String image;
  final String bloodGroup;
  final double height;
  final double weight;
  final Address address;
  final String university;
  final Bank bank;
  final Company company;
  final String role;

  UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.gender,
    required this.email,
    required this.phone,
    required this.username,
    required this.birthDate,
    required this.image,
    required this.bloodGroup,
    required this.height,
    required this.weight,
    required this.address,
    required this.university,
    required this.bank,
    required this.company,
    required this.role,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      age: json['age'] ?? 0,
      gender: json['gender'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      username: json['username'] ?? '',
      birthDate: json['birthDate'] ?? '',
      image: json['image'] ?? '',
      bloodGroup: json['bloodGroup'] ?? '',
      height: (json['height'] as num?)?.toDouble() ?? 0.0,
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      address: Address.fromJson(json['address'] ?? {}),
      university: json['university'] ?? '',
      bank: Bank.fromJson(json['bank'] ?? {}),
      company: Company.fromJson(json['company'] ?? {}),
      role: json['role'] ?? 'user',
    );
  }
}

class Address {
  final String address;
  final String city;
  final String state;
  final String country;

  Address({
    required this.address,
    required this.city,
    required this.state,
    required this.country,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      address: json['address'] ?? 'N/A',
      city: json['city'] ?? 'N/A',
      state: json['state'] ?? 'N/A',
      country: json['country'] ?? 'N/A',
    );
  }
}

class Company {
  final String department;
  final String name;
  final String title;
  final Address address;

  Company({
    required this.department,
    required this.name,
    required this.title,
    required this.address,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      department: json['department'] ?? 'N/A',
      name: json['name'] ?? 'N/A',
      title: json['title'] ?? 'N/A',
      address: Address.fromJson(json['address'] ?? {}),
    );
  }
}

class Bank {
  final String cardExpire;
  final String cardNumber;
  final String cardType;

  Bank({
    required this.cardExpire,
    required this.cardNumber,
    required this.cardType,
  });

  factory Bank.fromJson(Map<String, dynamic> json) {
    return Bank(
      cardExpire: json['cardExpire'] ?? 'N/A',
      cardNumber: json['cardNumber'] ?? 'N/A',
      cardType: json['cardType'] ?? 'N/A',
    );
  }
}

// ---------------------------------------------------------------------------
// 3. LOGIN SCREEN
// ---------------------------------------------------------------------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController(text: 'emilys');
  final TextEditingController _passwordController = TextEditingController(text: 'emilyspass');
  
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _loginAndFetchProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // BƯỚC 1: GỌI LOGIN API
      final loginResponse = await http.post(
        Uri.parse('https://dummyjson.com/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': _usernameController.text,
          'password': _passwordController.text,
        }),
      );

      if (loginResponse.statusCode != 200) {
        throw Exception("Đăng nhập thất bại");
      }
      
      final loginData = jsonDecode(loginResponse.body);
      final int userId = loginData['id'];
      
      // BƯỚC 2: GỌI USER PROFILE API (Để lấy full thông tin)
      final profileResponse = await http.get(
        Uri.parse('https://dummyjson.com/users/$userId'),
      );

      if (profileResponse.statusCode == 200) {
        final profileData = jsonDecode(profileResponse.body);
        final userProfile = UserProfile.fromJson(profileData);

        if (!mounted) return;
        
        // CHUYỂN TRANG
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ProfileScreen(user: userProfile)),
        );
      } else {
        throw Exception("Không lấy được thông tin User");
      }

    } catch (e) {
      setState(() {
        _errorMessage = "Lỗi: $e";
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_person, size: 80, color: Colors.blueAccent),
                const SizedBox(height: 20),
                const Text("Welcome Back", textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 40),

                TextFormField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: "Username",
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) => val!.isEmpty ? "Nhập username" : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Password",
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) => val!.isEmpty ? "Nhập password" : null,
                ),
                const SizedBox(height: 24),

                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(_errorMessage!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                  ),

                ElevatedButton(
                  onPressed: _isLoading ? null : _loginAndFetchProfile,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("LOGIN", style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
                const SizedBox(height: 20),
                const Text("Tài khoản mẫu: emilys / emilyspass", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. PROFILE SCREEN
// ---------------------------------------------------------------------------

class ProfileScreen extends StatelessWidget {
  final UserProfile user;

  const ProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], 
      appBar: AppBar(
        title: const Text("My Profile"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 30),
              decoration: const BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  CircleAvatar(radius: 60, backgroundImage: NetworkImage(user.image), backgroundColor: Colors.white),
                  const SizedBox(height: 16),
                  Text("${user.firstName} ${user.lastName}", style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text("${user.company.title} | ${user.role.toUpperCase()}", style: const TextStyle(fontSize: 16, color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Body Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  _buildSectionTitle("Personal Information"),
                  _buildCard([
                    _buildRow(Icons.cake, "Birth Date", user.birthDate),
                    _buildRow(Icons.person, "Age/Gender", "${user.age} / ${user.gender}"),
                    _buildRow(Icons.bloodtype, "Blood Group", user.bloodGroup),
                    _buildRow(Icons.height, "Height/Weight", "${user.height}cm / ${user.weight}kg"),
                  ]),

                  _buildSectionTitle("Contact Info"),
                  _buildCard([
                    _buildRow(Icons.email, "Email", user.email),
                    _buildRow(Icons.phone, "Phone", user.phone),
                    _buildRow(Icons.school, "University", user.university),
                  ]),

                  _buildSectionTitle("Work & Company"),
                  _buildCard([
                    _buildRow(Icons.business, "Company", user.company.name),
                    _buildRow(Icons.badge, "Title", user.company.title),
                    _buildRow(Icons.work, "Department", user.company.department),
                    _buildRow(Icons.location_city, "Work Addr", "${user.company.address.address}, ${user.company.address.city}"),
                  ]),
                  
                  _buildSectionTitle("Financial Info"),
                  _buildCard([
                    _buildRow(Icons.credit_card, "Card Type", user.bank.cardType),
                    _buildRow(Icons.numbers, "Card Number", "**** **** **** ${user.bank.cardNumber.length > 4 ? user.bank.cardNumber.substring(user.bank.cardNumber.length - 4) : '****'}"),
                    _buildRow(Icons.calendar_today, "Expires", user.bank.cardExpire),
                  ]),

                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.logout, color: Colors.white),
                      label: const Text("LOG OUT", style: TextStyle(color: Colors.white)),
                      onPressed: () {
                         Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginScreen()),
                            (route) => false,
                         );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8, left: 4),
      child: Align(alignment: Alignment.centerLeft, child: Text(title.toUpperCase(), style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14))),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(children: children),
    );
  }

  Widget _buildRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blueAccent, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}