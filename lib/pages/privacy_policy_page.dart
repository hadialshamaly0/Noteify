import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF2C2C54),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Privacy Policy',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF2C2C54),
                      const Color(0xFF6C63FF).withOpacity(0.3),
                    ],
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.privacy_tip_outlined,
                    size: 60,
                    color: Colors.white24,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoCard(
                    icon: Icons.info_outline,
                    title: 'Information We Collect',
                    content: 'Noteify is a fully offline note-taking application. We do not collect, store, or transmit any personal data to external servers. All your notes, images, and settings are stored locally on your device.',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.storage_outlined,
                    title: 'Local Data Storage',
                    content: 'Your notes are stored securely on your device using Hive database. This includes:\n• Note titles and content\n• Attached images\n• Categories and tags\n• User preferences',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.security_outlined,
                    title: 'Data Security',
                    content: 'Since all data is stored locally on your device, you have full control over your information. We recommend:\n• Regular device backups\n• Using device security features\n• Keeping your device updated',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.camera_alt_outlined,
                    title: 'Permissions',
                    content: 'Noteify may request the following permissions:\n• Camera: To capture photos for notes\n• Storage: To save and access images\n• These permissions are used only for app functionality',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.cloud_off_outlined,
                    title: 'No Cloud Sync',
                    content: 'We do not offer cloud synchronization. Your data remains exclusively on your device, ensuring maximum privacy.',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.analytics_outlined,
                    title: 'No Analytics',
                    content: 'We do not use any analytics, tracking, or advertising services. Your usage patterns and personal information stay private.',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.update_outlined,
                    title: 'Policy Updates',
                    content: 'We may update this privacy policy from time to time. Changes will be reflected in the app with the update date.',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.contact_mail_outlined,
                    title: 'Contact Us',
                    content: 'If you have any questions about this privacy policy, please contact us through the app store listing.',
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      'Last Updated: January 2025',
                      style: GoogleFonts.poppins(
                        color: Colors.white54,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C54).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF6C63FF),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}


