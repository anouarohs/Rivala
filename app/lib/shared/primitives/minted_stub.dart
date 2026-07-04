import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// S102 P1 — The Minted Stub: Rivala's most ownable visual asset.
///
/// Every earned-coin event renders as a perforated ledger ticket carrying
/// the REAL SHA-256 prefix of its `mining_blocks` row as a barcode-like
/// strip. Competitors' provenance is set dressing; ours is cryptographic
/// (chain v2, migration 0151). Surfaces: pick confirmation, wallet
/// transaction detail, mining celebrations.
///
/// Copy doctrine (lexicon S101): proof language only — "miné", "scellé",
/// "la chaîne n'oublie rien". Never token/crypto/value words (LAW-13).
class MintedStub extends StatelessWidget {
  const MintedStub({
    required this.amount,
    required this.blockHash,
    super.key,
    this.reason,
    this.timestamp,
    this.width = 300,
    this.accentColor,
    this.label,
  });

  /// Signed coin delta of this ledger event. Positive renders with a `+`
  /// prefix (minted); negative renders as-is (committed stake / sink).
  final int amount;

  /// The real block hash (full or prefix) from `mining_blocks`.
  ///
  /// Pass an empty string when NO block exists for this event (debits,
  /// stakes awaiting settlement): the barcode proof strip + tear line are
  /// then hidden entirely — the stub shows the ledger line only. Never
  /// fake a hash (proof language must stay cryptographically true).
  final String blockHash;

  /// Localized reason line (e.g. wallet.reason.* already localized).
  final String? reason;

  final DateTime? timestamp;
  final double width;

  /// Amount color. Null = gold (minted). Use teal for the "committed"
  /// stake variant, loss red for plain debits in the wallet ledger.
  final Color? accentColor;

  /// Header label override. Null = `stub.minted_label` — only keep the
  /// default when a real block backs this stub ([blockHash] non-empty).
  final String? label;

  String get _hashPrefix =>
      blockHash.length >= 16 ? blockHash.substring(0, 16) : blockHash;

  @override
  Widget build(BuildContext context) {
    final hasProof = blockHash.isNotEmpty;
    final accent = accentColor ?? AppColors.goldBrand;
    final ticket = Container(
      width: width,
      decoration: BoxDecoration(
        color: AppColors.surface3,
        border: Border.all(color: AppColors.borderTranslucent),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
            // ── Upper section: the mint ─────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (label ?? 'stub.minted_label'.tr()).toUpperCase(),
                    style: BrandTypography.mono(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        amount >= 0 ? '+$amount' : '$amount',
                        style: BrandTypography.speed(
                          fontSize: 34,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          'R-COINS',
                          style: BrandTypography.mono(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: accent.withValues(alpha: 0.7),
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (reason != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      reason!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BrandTypography.bodySmall,
                    ),
                  ],
                  if (timestamp != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      DateFormat.yMMMd(context.locale.toString())
                          .add_Hm()
                          .format(timestamp!.toLocal()),
                      style: BrandTypography.mono(
                        fontSize: 9,
                        color: AppColors.foregroundDim,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // ── Tear line + proof strip: only when a block exists ───
            if (hasProof) ...[
              SizedBox(
                height: 1,
                width: double.infinity,
                child: CustomPaint(painter: _DashedLinePainter()),
              ),

              // ── Lower strip: the cryptographic proof ──────────────
              Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 16,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _HashBarcodePainter(hash: _hashPrefix),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _hashPrefix,
                          style: BrandTypography.mono(
                            fontSize: 9,
                            color: AppColors.mutedForeground,
                            letterSpacing: 2.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'stub.chain_note'.tr(),
                    textAlign: TextAlign.right,
                    style: BrandTypography.mono(
                      fontSize: 8,
                      color: AppColors.foregroundDim,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
            ],
          ],
        ),
      );

    // No block minted (yet) → no notches, no tear line: the stub renders
    // as a plain rounded ledger line instead of a fake proof ticket.
    if (!hasProof) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ticket,
      );
    }
    return ClipPath(
      clipper: const _TicketClipper(notchRadius: 8, tearLineFromBottom: 56),
      child: ticket,
    );
  }
}

/// Ticket silhouette: rounded rect with two semicircular notches punched
/// at the tear line.
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper({
    required this.notchRadius,
    required this.tearLineFromBottom,
  });

  final double notchRadius;
  final double tearLineFromBottom;

  @override
  Path getClip(Size size) {
    final tearY = size.height - tearLineFromBottom;
    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(16),
        ),
      );
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, tearY), radius: notchRadius))
      ..addOval(
        Rect.fromCircle(center: Offset(size.width, tearY), radius: notchRadius),
      );
    return Path.combine(PathOperation.difference, body, notches);
  }

  @override
  bool shouldReclip(covariant _TicketClipper oldClipper) =>
      oldClipper.notchRadius != notchRadius ||
      oldClipper.tearLineFromBottom != tearLineFromBottom;
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..strokeWidth = 1;
    const dash = 5.0;
    const gap = 4.0;
    var x = 12.0;
    while (x < size.width - 12) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Renders the hash prefix as a barcode: each hex digit maps to a bar
/// whose width/height follow its value — the proof made visual.
class _HashBarcodePainter extends CustomPainter {
  const _HashBarcodePainter({required this.hash});

  final String hash;

  @override
  void paint(Canvas canvas, Size size) {
    if (hash.isEmpty) return;
    final paint = Paint()
      ..color = AppColors.foreground.withValues(alpha: 0.75);
    final slot = size.width / hash.length;
    for (var i = 0; i < hash.length; i++) {
      final v = int.tryParse(hash[i], radix: 16) ?? 0;
      final barW = 1.0 + (v % 3);
      final barH = size.height * (0.55 + (v / 15) * 0.45);
      canvas.drawRect(
        Rect.fromLTWH(
          i * slot + (slot - barW) / 2,
          size.height - barH,
          barW,
          barH,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HashBarcodePainter oldDelegate) =>
      oldDelegate.hash != hash;
}
