import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../models/user.dart';
import '../models/audit.dart';
import '../utils/ui_components.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  User? currentUser;
  List<Audit> recentAudits = [];
  bool isLoading = true;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh data when returning to dashboard (except for first load)
    if (!_isFirstLoad) {
      _loadDashboardData();
    }
    _isFirstLoad = false;
  }

  Future<void> _loadDashboardData() async {
    try {
      final user = await AuthService.getUserProfile();
      final audits = await ApiService.getAudits(limit: 5);
      
      setState(() {
        currentUser = user;
        recentAudits = audits;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        UIComponents.showSnackBar(context, 'Błąd ładowania danych: $e');
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: UIComponents.loadingCenter(),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Witaj, ${currentUser?.firstName ?? 'Użytkowniku'}!',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        currentUser?.company ?? 'AudIT',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/profile');
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // User name
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  currentUser?.firstName ?? 'Użytkownik',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Menu items grid
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  children: [
                    _buildMenuItem(
                      context: context,
                      icon: Icons.add,
                      title: 'Nowy Audyt',
                      route: '/new-audit',
                    ),
                    _buildMenuItem(
                      context: context,
                      icon: Icons.folder_outlined,
                      title: 'Audyty w trakcie',
                      route: '/audits-in-progress',
                    ),
                    _buildMenuItem(
                      context: context,
                      icon: Icons.download,
                      title: 'Raporty',
                      route: '/reports',
                    ),
                    _buildMenuItem(
                      context: context,
                      icon: Icons.settings,
                      title: 'Ustawienia',
                      route: '/settings',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String route,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, route);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: Colors.white,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
