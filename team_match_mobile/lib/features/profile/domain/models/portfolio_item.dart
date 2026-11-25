class PortfolioItem {
  final String id;
  final String title;
  final String? imageUrl;
  final String description;
  final String? link;
  final DateTime? date;
  final String verificationStatus; // 'unsubmitted', 'pending', 'verified', 'revision'
  String get status => verificationStatus;
  final String? reviewerNotes;
  final DateTime? verifiedAt;

  const PortfolioItem({
    required this.id,
    required this.title,
    this.imageUrl,
    this.description = '',
    this.link,
    this.date,
    this.verificationStatus = 'pending',
    this.reviewerNotes,
    this.verifiedAt,
  });

  Map<String, dynamic> toJson() {
    final statusIndo = verificationStatus == 'verified'
        ? 'terverifikasi'
        : (verificationStatus == 'revision' ? 'revisi' : 'menunggu');

    return {
      'id': id,
      'title': title,
      if (imageUrl != null) 'image_url': imageUrl,
      'description': description,
      if (link != null) 'link': link,
      if (link != null) 'file_url': link,
      if (date != null) 'date': date!.toIso8601String(),
      'verification_status': statusIndo,
      'status': statusIndo,
      if (reviewerNotes != null) 'reviewer_notes': reviewerNotes,
      if (verifiedAt != null) 'verified_at': verifiedAt!.toIso8601String(),
    };
  }

  factory PortfolioItem.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['verification_status'] ?? json['status'] ?? 'pending')
        .toString()
        .toLowerCase()
        .trim();

    String normalizedStatus;
    if (rawStatus == 'terverifikasi' || rawStatus == 'verified') {
      normalizedStatus = 'verified';
    } else if (rawStatus == 'revisi' || rawStatus == 'revision') {
      normalizedStatus = 'revision';
    } else {
      normalizedStatus = 'pending';
    }

    final rawLink = json['file_url']?.toString() ?? json['link']?.toString();
    final rawImage = json['image_url']?.toString();
    String? resolvedImage = rawImage;
    if ((resolvedImage == null || resolvedImage.isEmpty) && rawLink != null) {
      final lower = rawLink.toLowerCase();
      if (lower.endsWith('.png') ||
          lower.endsWith('.jpg') ||
          lower.endsWith('.jpeg') ||
          lower.endsWith('.webp') ||
          lower.endsWith('.gif')) {
        resolvedImage = rawLink;
      }
    }

    return PortfolioItem(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title']?.toString() ?? 'Portofolio',
      imageUrl: resolvedImage,
      description: json['description']?.toString() ?? '',
      link: rawLink,
      date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString())
          : null,
      verificationStatus: normalizedStatus,
      reviewerNotes: json['reviewer_notes']?.toString(),
      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'].toString())
          : null,
    );
  }

  PortfolioItem copyWith({
    String? id,
    String? title,
    String? imageUrl,
    String? description,
    String? link,
    DateTime? date,
    String? verificationStatus,
    String? reviewerNotes,
    DateTime? verifiedAt,
  }) {
    return PortfolioItem(
      id: id ?? this.id,
      title: title ?? this.title,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      link: link ?? this.link,
      date: date ?? this.date,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      reviewerNotes: reviewerNotes ?? this.reviewerNotes,
      verifiedAt: verifiedAt ?? this.verifiedAt,
    );
  }
}
