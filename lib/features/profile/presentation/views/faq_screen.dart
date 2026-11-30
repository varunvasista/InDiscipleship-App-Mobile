import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/constants/app_constants.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  static const List<({String question, String answer})> _faqs = [
    (
      question: 'How does the 12-week study schedule work?',
      answer:
          'The course consists of 60 guided lessons broken into 12 weeks. Each week includes 5 daily lessons designed to take about 12 minutes a day. That leaves you with 2 built-in grace days each week to catch up, reflect on what you\'ve learned, or meet with your mentor or small group.',
    ),
    (
      question: 'My daily reminder notifications aren\'t showing up. How do I fix this?',
      answer:
          'First, open the In Discipleship app and check your Settings / Notifications tab to make sure daily reminders are toggled ON and set to your preferred time.\n\nNext, check your phone\'s system settings (Settings > Notifications > In Discipleship on iPhone or Android) to ensure notifications are permitted for the app.',
    ),
    (
      question:
          'Are my reflection notes saved if I switch phones or reinstall the app?',
      answer:
          'Yes. As long as you are signed into your In Discipleship account, your 12-week progress and personal reflection notes are securely backed up to your profile so you can pick up right where you left off.',
    ),
    (
      question:
          'Can anyone else see the personal reflection notes I type into the app?',
      answer:
          'No. Your reflection notes are private to your personal account. They are there to help you process each day\'s Scripture and prepare for conversations with your mentor or small group.',
    ),
    (
      question: 'How do I reset my password?',
      answer:
          'On the login screen, tap "Forgot Password?" and enter the username associated with your account. You will then be asked to answer your security question. Once your answer is verified successfully, you can reset your password.',
    ),
    (
      question: 'How do I delete my account and personal data?',
      answer:
          'You can delete your account at any time inside the app by going to Settings / Profile > Delete Account and confirming your request.\n\nAlternatively, you can email [Your Support Email Address] with the subject "Delete My Account", and we will permanently remove your account and all saved notes within 7 business days.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          'FAQ',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'In Discipleship – Bible Study App',
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            for (final faq in _faqs)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                color: isDark
                    ? theme.colorScheme.surfaceContainerHighest
                    : theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: 0.5),
                  ),
                ),
                child: ExpansionTile(
                  leading: Icon(
                    Icons.question_answer_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    faq.question,
                    style: GoogleFonts.manrope(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SelectableText(
                        faq.answer.replaceAll(
                          '[Your Support Email Address]',
                          AppConstants.supportEmail,
                        ),
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          height: 1.6,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
