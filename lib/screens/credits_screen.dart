import 'package:flutter/material.dart';
import '../tracking.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import '../l10n/app_localizations.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $urlString');
    }
  }

  Widget _buildSectionHeader(String title, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0, bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            textAlign: TextAlign.left,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: tracking(context, 3.0),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 3,
            width: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
              borderRadius: BorderRadius.circular(2),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCreditCard(String name, String url) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF1F5F9), // Subtle grey-blue background
                foregroundColor: const Color(0xFF0077B5), // LinkedIn Blue text/icon
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(
                'LinkedIn Profile',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  letterSpacing: 0.5,
                ),
              ),
              onPressed: () => _launchUrl(url),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).creditsTitle,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            letterSpacing: tracking(context, 2.5),
            color: const Color(0xFF0F172A),
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          _buildSectionHeader(AppLocalizations.of(context).creditsMentor, context),
          _buildCreditCard(
            'Dr. Maninder Singh',
            'https://www.linkedin.com/in/msinghthapar/',
          ),

          _buildSectionHeader(AppLocalizations.of(context).creditsGuidance, context),
          _buildCreditCard(
            'Mr. Prabhjot Singh',
            'https://www.linkedin.com/in/singh-prabh/',
          ),
          _buildCreditCard(
            'Mr. Ishpuneet Singh',
            'https://www.linkedin.com/in/ips610/',
          ),

          _buildSectionHeader(AppLocalizations.of(context).creditsDevelopers, context),
          _buildCreditCard(
            'Ms. Avreet Kaur Bhullar',
            'https://www.linkedin.com/in/avreet-kaur-bhullar/',
          ),
          _buildCreditCard(
            'Ms. Harnoor Kaur',
            'https://www.linkedin.com/in/harnoor13/',
          ),
          _buildCreditCard(
            'Mr. Janak Arora',
            'https://www.linkedin.com/in/janak-arora-b2b812211',
          ),
          _buildCreditCard(
            'Mr. Namanmeet Singh',
            'https://www.linkedin.com/in/namanmeet-singh/',
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
