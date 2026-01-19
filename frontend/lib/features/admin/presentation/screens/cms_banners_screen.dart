import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class CMSBannersScreen extends StatelessWidget {
  const CMSBannersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('CMS Banners'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          // Rule 2: No Non-Functional UI.
          // ElevatedButton.icon(
          //   icon: const Icon(Icons.add),
          //   label: const Text('New Banner'),
          //   onPressed: () {},
          // ),
          const SizedBox(width: 16),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildBannerItem(
            'Welcome Promo',
            'Active',
            'assets/images/banner1.png',
          ),
          const SizedBox(height: 12),
          _buildBannerItem(
            'Finals Countdown',
            'Validating',
            'assets/images/banner2.png',
          ),
        ],
      ),
    );
  }

  Widget _buildBannerItem(String name, String status, String imagePath) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(
          image: AssetImage(imagePath), // Placeholder assets
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withValues(alpha: 0.7),
            BlendMode.darken,
          ),
        ),
      ),
      child: ListTile(
        title: Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          status,
          style: TextStyle(
            color: status == 'Active' ? Colors.green : Colors.orange,
            fontSize: 12,
          ),
        ),
        trailing: const SizedBox(),
      ),
    );
  }
}
