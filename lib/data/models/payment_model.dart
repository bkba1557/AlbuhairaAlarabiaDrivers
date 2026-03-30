// lib/data/models/payment/payment_model.dart
import 'package:flutter/material.dart';

class PaymentModel {
  final String id;
  final String orderId;
  final String userId;
  final String userName;
  final double totalAmount;
  final String currency;
  final BankTransferInfo bankTransfer;
  final ReceiptInfo receipt;
  final String status;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? rejectionReason;
  final String? adminNotes;
  final String? customerNotes;
  final DateTime paymentInitiatedAt;
  final DateTime? proofSubmittedAt;
  final DateTime? verifiedAt;
  final String paymentMethod;
  final int attemptCount;
  final DateTime lastAttemptAt;

  PaymentModel({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.userName,
    required this.totalAmount,
    required this.currency,
    required this.bankTransfer,
    required this.receipt,
    required this.status,
    this.reviewedBy,
    this.reviewedAt,
    this.rejectionReason,
    this.adminNotes,
    this.customerNotes,
    required this.paymentInitiatedAt,
    this.proofSubmittedAt,
    this.verifiedAt,
    required this.paymentMethod,
    required this.attemptCount,
    required this.lastAttemptAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['_id'] ?? json['id'],
      orderId: json['orderId'],
      userId: json['userId'],
      userName: json['userName'] ?? '',
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'SAR',
      bankTransfer: BankTransferInfo.fromJson(json['bankTransfer'] ?? {}),
      receipt: ReceiptInfo.fromJson(json['receipt'] ?? {}),
      status: json['status'] ?? 'hidden',
      reviewedBy: json['reviewedBy'],
      reviewedAt: json['reviewedAt'] != null ? DateTime.parse(json['reviewedAt']) : null,
      rejectionReason: json['rejectionReason'],
      adminNotes: json['adminNotes'],
      customerNotes: json['customerNotes'],
      paymentInitiatedAt: DateTime.parse(json['paymentInitiatedAt']),
      proofSubmittedAt: json['proofSubmittedAt'] != null ? DateTime.parse(json['proofSubmittedAt']) : null,
      verifiedAt: json['verifiedAt'] != null ? DateTime.parse(json['verifiedAt']) : null,
      paymentMethod: json['paymentMethod'] ?? 'bank_transfer',
      attemptCount: json['attemptCount'] ?? 1,
      lastAttemptAt: DateTime.parse(json['lastAttemptAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'userId': userId,
      'userName': userName,
      'totalAmount': totalAmount,
      'currency': currency,
      'bankTransfer': bankTransfer.toJson(),
      'receipt': receipt.toJson(),
      'status': status,
      'reviewedBy': reviewedBy,
      'reviewedAt': reviewedAt?.toIso8601String(),
      'rejectionReason': rejectionReason,
      'adminNotes': adminNotes,
      'customerNotes': customerNotes,
      'paymentInitiatedAt': paymentInitiatedAt.toIso8601String(),
      'proofSubmittedAt': proofSubmittedAt?.toIso8601String(),
      'verifiedAt': verifiedAt?.toIso8601String(),
      'paymentMethod': paymentMethod,
      'attemptCount': attemptCount,
      'lastAttemptAt': lastAttemptAt.toIso8601String(),
    };
  }

  String get statusText {
    const statusMap = {
      'hidden': 'مخفي',
      'pending': 'معلق',
      'waiting_proof': 'بانتظار الإثبات',
      'under_review': 'قيد المراجعة',
      'verified': 'تم التحقق',
      'rejected': 'مرفوض',
      'failed': 'فشل',
    };
    return statusMap[status] ?? status;
  }

  Color get statusColor {
    switch (status) {
      case 'verified':
        return Colors.green;
      case 'rejected':
      case 'failed':
        return Colors.red;
      case 'pending':
      case 'waiting_proof':
        return Colors.orange;
      case 'under_review':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  bool get isVerified => status == 'verified';
  bool get isPending => status == 'pending' || status == 'waiting_proof';
  bool get isRejected => status == 'rejected' || status == 'failed';
}

class BankTransferInfo {
  final String? bankName;
  final String? accountNumber;
  final String? accountName;
  final String? iban;
  final DateTime? transferDate;
  final String? referenceNumber;

  BankTransferInfo({
    this.bankName,
    this.accountNumber,
    this.accountName,
    this.iban,
    this.transferDate,
    this.referenceNumber,
  });

  factory BankTransferInfo.fromJson(Map<String, dynamic> json) {
    return BankTransferInfo(
      bankName: json['bankName'],
      accountNumber: json['accountNumber'],
      accountName: json['accountName'],
      iban: json['iban'],
      transferDate: json['transferDate'] != null ? DateTime.parse(json['transferDate']) : null,
      referenceNumber: json['referenceNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bankName': bankName,
      'accountNumber': accountNumber,
      'accountName': accountName,
      'iban': iban,
      'transferDate': transferDate?.toIso8601String(),
      'referenceNumber': referenceNumber,
    };
  }

  bool get isEmpty {
    return bankName == null &&
        accountNumber == null &&
        accountName == null &&
        iban == null;
  }
}

class ReceiptInfo {
  final String file;
  final String fileName;
  final int fileSize;
  final DateTime? uploadedAt;

  ReceiptInfo({
    required this.file,
    required this.fileName,
    required this.fileSize,
    this.uploadedAt,
  });

  factory ReceiptInfo.fromJson(Map<String, dynamic> json) {
    return ReceiptInfo(
      file: json['file'] ?? '',
      fileName: json['fileName'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      uploadedAt: json['uploadedAt'] != null ? DateTime.parse(json['uploadedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'file': file,
      'fileName': fileName,
      'fileSize': fileSize,
      'uploadedAt': uploadedAt?.toIso8601String(),
    };
  }

  bool get hasFile => file.isNotEmpty;
  String get fileSizeFormatted {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1048576) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize / 1048576).toStringAsFixed(1)} MB';
  }
}