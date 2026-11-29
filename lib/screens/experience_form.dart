import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _title = "";
  String _description = "";
  String _category = "internship";
  String _thumbnail = "";
  DateTime? _endedAt;

  bool _submitting = false;

  final List<String> _categories = [
    'internship',
    'research',
    'volunteer',
    'part-time',
    'full-time',
    'freelance',
  ];

  bool _isValidURL(String? url) {
    return Uri.parse(url ?? '').isAbsolute;
  }

  void _resetForm() {
    _endedAt = null;
    _category = _categories[0];
    _formKey.currentState!.reset();
  }

  Future<void> _selectDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _endedAt ?? DateTime.now(),
      firstDate: DateTime(2007),
      lastDate: DateTime.now(),
    );

    setState(() {
      _endedAt = pickedDate;
    });
  }

  Future<bool> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return false;

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) {
      return false;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final authState = context.read<AuthState>();
      final token = authState.token;

      if (token == null || token.isEmpty) {
        if (!mounted) return false;

        final loggedIn = await ensureLoggedIn(context);
        if (!loggedIn || !mounted) return false;
      }

      final activeToken = context.read<AuthState>().token;
      if (activeToken == null || activeToken.isEmpty) return false;

      final experience = Experience(
        title: _title,
        description: _description,
        thumbnail: _thumbnail,
        category: _category,
        endedAt: _endedAt,
      );

      await context.read<ApiClient>().createExperience(
        experience,
        token: activeToken,
      );

      if (!mounted) return false;
    } on ApiException catch (error) {
      // Handle kode status 401
      if (error.statusCode == 401 && mounted) {
        await context.read<AuthState>().logout();

        if (!mounted) return false;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi berakhir. Silakan login kembali.'),
          ),
        );

        await ensureLoggedIn(context);
        return false;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              "Gagal menambah Pengalaman: ${error.formattedMessage()} (${error.statusCode})",
            ),
          ),
        );
      return false;
    } finally {
      setState(() {
        if (mounted) _submitting = false;
      });
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Add Experience Form')),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Experience Title ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: "Experience Title",
                    labelText: "Experience Title",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _title = value!;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Experience title cannot be empty!";
                    }
                    return null;
                  },
                ),
              ),

              // === Description ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: "Experience Description",
                    labelText: "Experience Description",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _description = value!;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Experience description cannot be empty!";
                    }
                    return null;
                  },
                ),
              ),

              // == Category ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: "Category",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  initialValue: _category,
                  items: _categories
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ),
                      )
                      .toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _category = newValue!;
                    });
                  },
                ),
              ),

              // === Thumbnail ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: "Thumbnail image URL (Optional)",
                    labelText: "Experience Thumbnail",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _thumbnail = value!;
                    });
                  },
                  validator: (String? value) {
                    if (value!.isNotEmpty && !_isValidURL(value)) {
                      return "Thumbnail URL is invalid!";
                    }
                    return null;
                  },
                ),
              ),

              // === Ended at ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  spacing: 8.0,
                  children: [
                    Text('Ended At:'),
                    OutlinedButton(
                      onPressed: _selectDate,
                      child: Text(
                        _endedAt != null
                            ? '${_endedAt!.day}/${_endedAt!.month}/${_endedAt!.year}'
                            : 'Ongoing',
                      ),
                    ),
                  ],
                ),
              ),

              // === Tombol Simpan ===
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(Colors.indigo),
                    ),
                    onPressed: () async {
                      final success = await _submit();

                      if (!success || !context.mounted) return;

                      showDialog(
                        context: context,
                        builder: (dialogContext) {
                          return AlertDialog(
                            title: const Text(
                              'Pengalaman berhasil ditambahkan!',
                            ),
                            content: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Experience title: $_title'),
                                  Text('Description: $_description'),
                                  Text('Category: $_category'),
                                  Text('Thumbnail: $_thumbnail'),
                                  Text('Ended At: $_endedAt'),
                                ],
                              ),
                            ),
                            actions: [
                              TextButton(
                                child: const Text('OK'),
                                onPressed: () {
                                  Navigator.pop(dialogContext);
                                  Navigator.pop(context);
                                },
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: const Text(
                      "Save",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),

              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: OutlinedButton(
                    style: ButtonStyle(
                      foregroundColor: WidgetStateProperty.all(Colors.indigo),
                    ),
                    onPressed: () {
                      _resetForm();
                    },
                    child: const Text("Reset"),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
