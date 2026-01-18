import 'package:flutter/material.dart';
import 'modele/Redacteur.dart';
import 'services/DatabaseManager.dart';

void main() => runApp(const MonApplication());

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFE91E63),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFE91E63),
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const RedacteurInterface(),
    );
  }
}

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  
  final DatabaseManager _dbManager = DatabaseManager();
  List<Redacteur> _redacteurs = [];

  @override
  void initState() {
    super.initState();
    _chargerRedacteurs();
  }

  void _chargerRedacteurs() async {
    final data = await _dbManager.recupererRedacteurs();
    setState(() {
      _redacteurs = data;
    });
  }

  void _ajouterRedacteur() async {
    if (_nomController.text.isNotEmpty) {
      await _dbManager.insererRedacteur(Redacteur(
        nom: _nomController.text,
        prenom: _prenomController.text,
        email: _emailController.text,
      ));
      _nomController.clear();
      _prenomController.clear();
      _emailController.clear();
      _chargerRedacteurs();
    }
  }

  void _afficherDialogueModification(Redacteur redacteur) {
    final nomEdit = TextEditingController(text: redacteur.nom);
    final prenomEdit = TextEditingController(text: redacteur.prenom);
    final emailEdit = TextEditingController(text: redacteur.email);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Modifier Rédacteur"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nomEdit, decoration: const InputDecoration(labelText: 'Nouveau Nom')),
            TextField(controller: prenomEdit, decoration: const InputDecoration(labelText: 'Nouveau Prénom')),
            TextField(controller: emailEdit, decoration: const InputDecoration(labelText: 'Nouvel Email')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          TextButton(
            onPressed: () async {
              await _dbManager.updateRedacteur(Redacteur(
                id: redacteur.id,
                nom: nomEdit.text,
                prenom: prenomEdit.text,
                email: emailEdit.text,
              ));
              Navigator.pop(context);
              _chargerRedacteurs();
            },
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const Drawer(), 
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white), 
        title: const Text(
          "Gestion des rédacteurs",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(controller: _nomController, decoration: const InputDecoration(labelText: 'Nom')),
                TextField(controller: _prenomController, decoration: const InputDecoration(labelText: 'Prénom')),
                TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE91E63),
                    ),
                    onPressed: _ajouterRedacteur,
                    child: const Text("+ Ajouter un Rédacteur", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: _redacteurs.length,
              itemBuilder: (context, index) {
                final r = _redacteurs[index];
                return ListTile(
                  leading: const Icon(Icons.person, color: Colors.grey),
                  title: Text("${r.nom} ${r.prenom}"),
                  subtitle: Text(r.email),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.grey),
                        onPressed: () => _afficherDialogueModification(r),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.grey),
                        onPressed: () async {
                          await _dbManager.supprimerRedacteur(r.id!);
                          _chargerRedacteurs();
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
