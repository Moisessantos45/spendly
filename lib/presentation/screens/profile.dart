import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController(
    text: 'Moy45',
  );
  final TextEditingController _nicknameController = TextEditingController(
    text: '@moydev',
  );
  final TextEditingController _emailController = TextEditingController(
    text: 'moy45@email.com',
  );
  final TextEditingController _phoneController = TextEditingController(
    text: '+52 123 456 7890',
  );
  final TextEditingController _locationController = TextEditingController(
    text: 'CDMX, México',
  );
  XFile? _avatar;

  Future<void> _pickAvatar() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _avatar = image;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final Color primaryAccent = const Color(0xFFfebd00); // mantener botón
    final Color pageBackground = const Color(0xFFfff9e9);
    final Color fieldFill = Colors.grey.shade50; // más claro y suave
    final Color iconColor = Colors.grey.shade600; // iconos menos saturados

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFFfff9e9),
        foregroundColor: Colors.black,
        surfaceTintColor: const Color(0xFFfff9e9),
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              width: width * 0.94,
              padding: EdgeInsets.symmetric(
                vertical: width * 0.06,
                horizontal: width * 0.06,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: width * 0.14,
                        backgroundColor: primaryAccent,
                        backgroundImage: _avatar != null
                            ? Image.file(File(_avatar!.path)).image
                            : null,
                        child: _avatar == null
                            ? Icon(
                                Icons.account_circle,
                                size: width * 0.20,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: InkWell(
                          onTap: _pickAvatar,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFfebd00),
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(8),
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: width * 0.045),
                  _buildTextField(
                    _nameController,
                    'Nombre',
                    Icons.person,
                    iconColor,
                    fieldFill,
                  ),
                  SizedBox(height: width * 0.03),
                  _buildTextField(
                    _nicknameController,
                    'Apodo',
                    Icons.alternate_email,
                    iconColor,
                    fieldFill,
                  ),
                  SizedBox(height: width * 0.04),
                  const Divider(height: 1.5),
                  SizedBox(height: width * 0.04),
                  _buildTextField(
                    _emailController,
                    'Email',
                    Icons.email,
                    iconColor,
                    fieldFill,
                  ),
                  SizedBox(height: width * 0.025),
                  _buildTextField(
                    _phoneController,
                    'Teléfono',
                    Icons.phone,
                    iconColor,
                    fieldFill,
                  ),
                  SizedBox(height: width * 0.025),
                  _buildTextField(
                    _locationController,
                    'Ubicación',
                    Icons.location_on,
                    iconColor,
                    fieldFill,
                  ),
                  SizedBox(height: width * 0.05),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryAccent,
                      foregroundColor: Colors.black,
                      minimumSize: Size(width * 0.72, 48),
                      padding: EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      // Guardar datos (implementar lógica)
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Datos guardados')),
                      );
                    },
                    child: const Text(
                      'Guardar cambios',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
    Color iconColor,
    Color fillColor,
  ) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: iconColor),
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade700, fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: iconColor.withAlpha(600)),
        ),
        filled: true,
        fillColor: fillColor,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14.0,
          horizontal: 12.0,
        ),
      ),
    );
  }
}
