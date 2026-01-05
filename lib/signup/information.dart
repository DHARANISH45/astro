import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Create Profile',
      theme: ThemeData(
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      home: const CreateProfilePage(),
    );
  }
}

class CreateProfilePage extends StatefulWidget {
  const CreateProfilePage({super.key});
  @override
  State<CreateProfilePage> createState() => _CreateProfilePageState();
}

class _CreateProfilePageState extends State<CreateProfilePage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameCtrl = TextEditingController();
  final _placeCtrl = TextEditingController();

  // Gender & Zodiac
  final _genders = const ['Male', 'Female', 'Other'];
  final _zodiacs = const [
    'Aries','Taurus','Gemini','Cancer','Leo','Virgo',
    'Libra','Scorpio','Sagittarius','Capricorn','Aquarius','Pisces'
  ];
  String? _gender;
  String? _zodiac;

  // DOB: Date / Day / Year
  final List<int> _dateList = List.generate(31, (i) => i + 1);
  final List<String> _monthList = const [
    'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
  ];
  final List<int> _yearList = List.generate(110, (i) => DateTime.now().year - i);

  int? _dobDate;      // 1–31
  String? _dobMonth;  // Jan–Dec
  int? _dobYear;      // e.g., 2001

  // Time of Birth: Hour / Min / Sec (24h)
  final List<int> _hours = List.generate(24, (i) => i);
  final List<int> _minsSecs = List.generate(60, (i) => i);
  int? _tHour;
  int? _tMin;
  int? _tSec;

  // Jadhagam file
  String? _jadhagamFileName;
  PlatformFile? _jadhagamFile;

  Future<void> _pickJadhagam() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf','jpg','jpeg','png'],
      withData: false,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _jadhagamFile = result.files.first;
        _jadhagamFileName = _jadhagamFile!.name;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final dob = (_dobDate != null && _dobMonth != null && _dobYear != null)
        ? '$_dobDate-$_dobMonth-$_dobYear'
        : '—';

    final tob = (_tHour != null && _tMin != null && _tSec != null)
        ? '${_tHour!.toString().padLeft(2,'0')}:'
          '${_tMin!.toString().padLeft(2,'0')}:'
          '${_tSec!.toString().padLeft(2,'0')}'
        : '—';

    // For now, just show a summary. Hook this to your backend as needed.
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Profile Summary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${_nameCtrl.text}'),
            Text('Gender: ${_gender ?? "—"}'),
            Text('DOB: $dob'),
            Text('Time of Birth: $tob'),
            Text('Place: ${_placeCtrl.text}'),
            Text('Zodiac: ${_zodiac ?? "—"}'),
            Text('Jadhagam: ${_jadhagamFileName ?? "Not uploaded"}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _placeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = const LinearGradient(
      colors: [Color(0xFFd7a2ff), Color(0xFF7b2cff)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      // Header
                      Container(
                        margin: const EdgeInsets.only(top: 8, bottom: 16),
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          gradient: gradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Text(
                            'Create profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),

                      // Name
                      const Text('Name', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(hintText: 'Enter Name'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
                      ),
                      const SizedBox(height: 16),

                      // Gender
                      const Text('Gender', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _gender,
                        items: _genders.map((g) =>
                          DropdownMenuItem(value: g, child: Text(g))).toList(),
                        onChanged: (v) => setState(() => _gender = v),
                        decoration: const InputDecoration(hintText: 'Enter Gender'),
                      ),
                      const SizedBox(height: 16),

                      // Date of Birth
                      const Text('Date of Birth', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _dobDate,
                              items: _dateList.map((d) =>
                                DropdownMenuItem(value: d, child: Text(d.toString()))).toList(),
                              onChanged: (v) => setState(() => _dobDate = v),
                              decoration: const InputDecoration(hintText: 'Date'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _dobMonth,
                              items: _monthList.map((m) =>
                                DropdownMenuItem(value: m, child: Text(m))).toList(),
                              onChanged: (v) => setState(() => _dobMonth = v),
                              decoration: const InputDecoration(hintText: 'Day'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _dobYear,
                              items: _yearList.map((y) =>
                                DropdownMenuItem(value: y, child: Text(y.toString()))).toList(),
                              onChanged: (v) => setState(() => _dobYear = v),
                              decoration: const InputDecoration(hintText: 'Year'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Time of Birth
                      const Text('Time of Birth', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _tHour,
                              items: _hours.map((h) =>
                                DropdownMenuItem(value: h, child: Text(h.toString().padLeft(2,'0')))).toList(),
                              onChanged: (v) => setState(() => _tHour = v),
                              decoration: const InputDecoration(hintText: 'Hour'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _tMin,
                              items: _minsSecs.map((m) =>
                                DropdownMenuItem(value: m, child: Text(m.toString().padLeft(2,'0')))).toList(),
                              onChanged: (v) => setState(() => _tMin = v),
                              decoration: const InputDecoration(hintText: 'Min'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _tSec,
                              items: _minsSecs.map((s) =>
                                DropdownMenuItem(value: s, child: Text(s.toString().padLeft(2,'0')))).toList(),
                              onChanged: (v) => setState(() => _tSec = v),
                              decoration: const InputDecoration(hintText: 'Sec'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Place of Birth
                      const Text('Place of Birth', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _placeCtrl,
                        decoration: const InputDecoration(hintText: 'Enter a district'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter place of birth' : null,
                      ),
                      const SizedBox(height: 16),

                      // Zodiac
                      const Text('Your Zodiac', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _zodiac,
                        items: _zodiacs.map((z) =>
                          DropdownMenuItem(value: z, child: Text(z))).toList(),
                        onChanged: (v) => setState(() => _zodiac = v),
                        decoration: const InputDecoration(hintText: 'Select you Zodiac'),
                      ),
                      const SizedBox(height: 16),

                      // Upload Jadhagam
                      const Text('Upload jadhagam', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              readOnly: true,
                              decoration: InputDecoration(
                                hintText: _jadhagamFileName ?? 'Select file',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: _pickJadhagam,
                            icon: const Icon(Icons.image_search_outlined),
                            tooltip: 'Choose file',
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // Submit
                      SizedBox(
                        height: 46,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: gradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _submit,
                            child: const Text(
                              'Get Started',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
