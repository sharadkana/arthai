import '../entities/intelligence.dart';

/// Official Indian regulatory & public financial source registry.
/// Never presents assumed rates as verified current rates.
class OfficialSourceRegistry {
  const OfficialSourceRegistry._();

  static List<OfficialSourceRecord> get baselineSources {
    final now = DateTime(2026, 12, 30);
    final staleDate = DateTime(2026, 10, 1);

    return [
      OfficialSourceRecord(
        id: 'src_rbi',
        sourceName: 'RBI',
        sourceUrl: 'https://www.rbi.org.in/',
        title: 'Reserve Bank of India — Policy Repo & Deposit Directions',
        dataType: 'Monetary Policy / Banking Directions',
        retrievedAt: staleDate,
        effectiveFrom: DateTime(2026, 10, 1),
        lastVerificationDate: staleDate,
        freshnessStatus: FreshnessStatus.unverified,
        summary:
            'Bank FD/RD rates vary by bank and tenure. Verify current RBI repo rate and bank schedule before committing.',
        notes: 'Live fetch disabled in ₹0 offline mode; marked UNVERIFIED until user refreshes.',
      ),
      OfficialSourceRecord(
        id: 'src_amfi',
        sourceName: 'AMFI',
        sourceUrl: 'https://www.amfiindia.com/spages/NAVAll.txt',
        title: 'AMFI India — Daily Mutual Fund NAV Feed',
        dataType: 'Mutual Fund NAVs',
        retrievedAt: staleDate,
        effectiveFrom: DateTime(2026, 10, 1),
        lastVerificationDate: staleDate,
        freshnessStatus: FreshnessStatus.unverified,
        summary:
            'Market-linked mutual fund returns are not guaranteed. Check official AMFI NAV feed and Scheme Information Document.',
      ),
      OfficialSourceRecord(
        id: 'src_sebi',
        sourceName: 'SEBI',
        sourceUrl: 'https://www.sebi.gov.in/',
        title: 'SEBI — Investor Education & Registered Intermediaries',
        dataType: 'Regulatory Framework & Risk Disclosures',
        retrievedAt: now,
        effectiveFrom: DateTime(2026, 1, 1),
        lastVerificationDate: now,
        freshnessStatus: FreshnessStatus.verified,
        summary:
            'ArthAI provides educational financial analysis only and is not a SEBI-registered investment adviser.',
      ),
      OfficialSourceRecord(
        id: 'src_epfo',
        sourceName: 'EPFO',
        sourceUrl: 'https://www.epfindia.gov.in/',
        title: 'EPFO — Employees Provident Fund Interest Notification',
        dataType: 'EPF Interest Rate',
        retrievedAt: staleDate,
        effectiveFrom: DateTime(2025, 4, 1),
        effectiveTo: DateTime(2026, 3, 31),
        lastVerificationDate: staleDate,
        freshnessStatus: FreshnessStatus.stale,
        summary:
            'EPF interest rates are notified annually by EPFO / Ministry of Finance. Check official circular for FY 2026-27.',
      ),
      OfficialSourceRecord(
        id: 'src_pfrda',
        sourceName: 'PFRDA',
        sourceUrl: 'https://www.pfrda.org.in/',
        title: 'PFRDA — National Pension System (NPS) & APY Guidelines',
        dataType: 'Pension & Lock-in Rules',
        retrievedAt: now,
        effectiveFrom: DateTime(2026, 1, 1),
        lastVerificationDate: now,
        freshnessStatus: FreshnessStatus.verified,
        summary:
            'NPS Tier-I carries market-linked returns and exit/annuity rules under PFRDA.',
      ),
      OfficialSourceRecord(
        id: 'src_indiapost',
        sourceName: 'India Post / MoF',
        sourceUrl: 'https://www.indiapost.gov.in/',
        title: 'Ministry of Finance — Small Savings Schemes (PPF, NSC, SSY, SCSS)',
        dataType: 'Quarterly Small Savings Rates',
        retrievedAt: staleDate,
        effectiveFrom: DateTime(2026, 10, 1),
        effectiveTo: DateTime(2026, 12, 31),
        lastVerificationDate: staleDate,
        freshnessStatus: FreshnessStatus.unverified,
        summary:
            'PPF, SSY, and NSC rates are reviewed quarterly by the Ministry of Finance. Verify current quarter notification.',
      ),
      OfficialSourceRecord(
        id: 'src_irdai',
        sourceName: 'IRDAI',
        sourceUrl: 'https://irdai.gov.in/',
        title: 'IRDAI — Insurance Protection & Surrender Value Rules',
        dataType: 'Insurance Regulations',
        retrievedAt: now,
        effectiveFrom: DateTime(2026, 1, 1),
        lastVerificationDate: now,
        freshnessStatus: FreshnessStatus.verified,
        summary:
            'Separate pure term protection from investment-linked endowment plans when evaluating IRR.',
      ),
      OfficialSourceRecord(
        id: 'src_incometax',
        sourceName: 'Income Tax Dept',
        sourceUrl: 'https://www.incometax.gov.in/',
        title: 'Income Tax Department — Capital Gains & 80C/NPS Rules',
        dataType: 'Taxation Rules',
        retrievedAt: staleDate,
        effectiveFrom: DateTime(2026, 4, 1),
        lastVerificationDate: staleDate,
        freshnessStatus: FreshnessStatus.unverified,
        summary:
            'Verify Old vs New Tax Regime slabs and STCG/LTCG rates on the official e-Filing portal before tax planning.',
      ),
    ];
  }
}
