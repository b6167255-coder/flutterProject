import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const CountryApp());
}

class CountryApp extends StatelessWidget {
  const CountryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Country Finder',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const CountrySearchScreen(),
    );
  }
}

class CountrySearchScreen extends StatefulWidget {
  const CountrySearchScreen({super.key});

  @override
  State<CountrySearchScreen> createState() => _CountrySearchScreenState();
}

class _CountrySearchScreenState extends State<CountrySearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Map<String, dynamic>? _countryData;
  bool _isLoading = false;
  String _errorMessage = '';

  // פונקציה לביצוע קריאת ה-API
  Future<void> fetchCountryData(String countryName) async {
    if (countryName.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _countryData = null;
    });

    final url = Uri.parse('https://restcountries.com/v3.1/name/$countryName');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          setState(() {
            _countryData = data[0]; // לוקחים את התוצאה הראשונה שחזרה
          });
        }
      } else {
        setState(() {
          _errorMessage = 'מדינה לא נמצאה. נסה שוב באנגלית.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'שגיאת תקשורת: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('חיפוש מידע על מדינות'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // שדה קלט לחיפוש
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'הכנס שם מדינה (באנגלית)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => fetchCountryData(_controller.text.trim()),
                ),
              ),
              onSubmitted: (value) => fetchCountryData(value.trim()),
            ),
            const SizedBox(height: 20),

            // מציג אינדיקטור טעינה, שגיאה או את תוצאת המידע
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_errorMessage.isNotEmpty)
              Text(_errorMessage, style: const TextStyle(color: Colors.red, fontSize: 16))
            else if (_countryData != null)
              _buildCountryCard()
            else
              const Text('הקלד שם מדינה כדי להתחיל'),
          ],
        ),
      ),
    );
  }

  // ווידג'ט מעוצב להצגת הנתונים שחזרו מה-API
  Widget _buildCountryCard() {
    final name = _countryData!['name']['common'] ?? 'אין נתונים';
    final capital = (_countryData!['capital'] as List?)?.first ?? 'אין עיר בירה';
    final population = _countryData!['population'] ?? 'לא ידוע';
    final flagUrl = _countryData!['flags']['png'] ?? '';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (flagUrl.isNotEmpty)
              Image.network(flagUrl, height: 100, fit: BoxFit.contain),
            const SizedBox(height: 16),
            Text(
              name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.location_city, color: Colors.blue),
              title: const Text('עיר בירה'),
              subtitle: Text(capital),
            ),
            ListTile(
              leading: const Icon(Icons.people, color: Colors.green),
              title: const Text('אוכלוסייה'),
              subtitle: Text(population.toString()),
            ),
          ],
        ),
      ),
    );
  }
}