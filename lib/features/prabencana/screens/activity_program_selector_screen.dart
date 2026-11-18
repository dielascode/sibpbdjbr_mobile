import 'package:flutter/material.dart';

import '../models/models.dart';


class ActivityProgramSelectorScreen extends StatelessWidget {
  const ActivityProgramSelectorScreen({
    super.key,
    required this.onProgramSelected,
  });

  final ValueChanged<String> onProgramSelected;

  static const Color _navy = Color(0xFF002147);
  static const Color _orange = Color(0xFFFF8C00);
  static const Color _background = Color(0xFFF5F7FB);
  static const Color _text = Color(0xFF172B4D);
  static const Color _muted = Color(0xFF718096);
  static const Color _border = Color(0xFFE5EAF1);

  static String _descriptionFor(String program) {
    switch (program) {
      case PrabencanaProgram.destana:
        return 'Catat kegiatan desa atau kelurahan tangguh bencana.';
      case PrabencanaProgram.kencana:
        return 'Catat kegiatan penguatan kesiapsiagaan tingkat kecamatan.';
      case PrabencanaProgram.pestana:
        return 'Catat kegiatan kesiapsiagaan di lingkungan pesantren.';
      case PrabencanaProgram.spab:
        return 'Catat kegiatan satuan pendidikan aman bencana, termasuk jumlah siswa, guru, dan tenaga kependidikan.';
      default:
        return 'Catat aktivitas operasional pada program prabencana yang dipilih.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _text,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        titleSpacing: 4,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Catat Aktivitas Operasional',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 2),
            Text(
              'Pilih program prabencana',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: _muted,
              ),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: _border),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _navy,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x2E002147),
                    blurRadius: 24,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: Color(0xFFFFB45C),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'PENCATATAN KEGIATAN',
                        style: TextStyle(
                          color: Color(0xFFFFB45C),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Aktivitas apa yang ingin dicatat?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Pilih salah satu program. Formulir berikutnya akan menyesuaikan data master dan kebutuhan pencatatan program tersebut.',
                    style: TextStyle(
                      color: Color(0xCCFFFFFF),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            for (final String program in PrabencanaProgram.all) ...<Widget>[
              _ProgramOptionCard(
                program: program,
                description: _descriptionFor(program),
                onTap: () => onProgramSelected(program),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 8),
            const Text(
              'Data master program dikelola melalui website. Melalui aplikasi mobile ini, petugas mencatat aktivitas operasional pada program yang dipilih.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgramOptionCard extends StatelessWidget {
  const _ProgramOptionCard({
    required this.program,
    required this.description,
    required this.onTap,
  });

  final String program;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: ActivityProgramSelectorScreen._border),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x0D172B4D),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: PrabencanaProgram.color(program),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  PrabencanaProgram.icon(program),
                  color: PrabencanaProgram.foreground(program),
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      program,
                      style: const TextStyle(
                        color: ActivityProgramSelectorScreen._navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      PrabencanaProgram.fullName(program),
                      style: const TextStyle(
                        color: ActivityProgramSelectorScreen._text,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: ActivityProgramSelectorScreen._muted,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_rounded,
                color: ActivityProgramSelectorScreen._orange,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
