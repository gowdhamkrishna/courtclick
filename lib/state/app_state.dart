import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class Signatory {
  final String id;
  final String name;
  final String company;
  final String gender;
  final String phone;
  final String email;

  Signatory({
    required this.id,
    required this.name,
    required this.company,
    required this.gender,
    required this.phone,
    required this.email,
  });

  Signatory copyWith({
    String? id,
    String? name,
    String? company,
    String? gender,
    String? phone,
    String? email,
  }) {
    return Signatory(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      gender: gender ?? this.gender,
      phone: phone ?? this.phone,
      email: email ?? this.email,
    );
  }
}

class SignatureBox {
  final String signatoryId;
  final String signatoryName;
  final double x;
  final double y;
  final int pageIndex;
  final double width;
  final double height;

  SignatureBox({
    required this.signatoryId,
    required this.signatoryName,
    required this.x,
    required this.y,
    required this.pageIndex,
    this.width = 120.0,
    this.height = 45.0,
  });

  SignatureBox copyWith({
    String? signatoryId,
    String? signatoryName,
    double? x,
    double? y,
    int? pageIndex,
    double? width,
    double? height,
  }) {
    return SignatureBox(
      signatoryId: signatoryId ?? this.signatoryId,
      signatoryName: signatoryName ?? this.signatoryName,
      x: x ?? this.x,
      y: y ?? this.y,
      pageIndex: pageIndex ?? this.pageIndex,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }
}

class DocumentRequest {
  final String id;
  final String title;
  final String type;
  final String initiatorName;
  final String createdDate;
  final String status;
  final String dateSigned;
  final List<Signatory> signatories;
  final List<SignatureBox> signatureBoxes;
  final String referenceNumber;
  final String amount;

  DocumentRequest({
    required this.id,
    required this.title,
    required this.type,
    required this.initiatorName,
    required this.createdDate,
    required this.status,
    required this.dateSigned,
    required this.signatories,
    required this.signatureBoxes,
    required this.referenceNumber,
    required this.amount,
  });

  DocumentRequest copyWith({
    String? id,
    String? title,
    String? type,
    String? initiatorName,
    String? createdDate,
    String? status,
    String? dateSigned,
    List<Signatory>? signatories,
    List<SignatureBox>? signatureBoxes,
    String? referenceNumber,
    String? amount,
  }) {
    return DocumentRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      initiatorName: initiatorName ?? this.initiatorName,
      createdDate: createdDate ?? this.createdDate,
      status: status ?? this.status,
      dateSigned: dateSigned ?? this.dateSigned,
      signatories: signatories ?? this.signatories,
      signatureBoxes: signatureBoxes ?? this.signatureBoxes,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      amount: amount ?? this.amount,
    );
  }
}

class AppStateData {
  final List<DocumentRequest> allRequests;
  final List<Signatory> currentDraftSignatories;
  final String? currentDraftDocumentName;
  final String? currentDraftDocumentSize;
  final String? currentDraftDocumentDate;
  final List<SignatureBox> placedSignatureBoxes;
  final DocumentRequest? activeRequest;
  final String paymentStatus;
  final bool aadhaarVerified;
  final bool otpVerified;

  AppStateData({
    required this.allRequests,
    required this.currentDraftSignatories,
    this.currentDraftDocumentName,
    this.currentDraftDocumentSize,
    this.currentDraftDocumentDate,
    required this.placedSignatureBoxes,
    this.activeRequest,
    this.paymentStatus = 'none',
    this.aadhaarVerified = false,
    this.otpVerified = false,
  });

  AppStateData copyWith({
    List<DocumentRequest>? allRequests,
    List<Signatory>? currentDraftSignatories,
    String? currentDraftDocumentName,
    String? currentDraftDocumentSize,
    String? currentDraftDocumentDate,
    List<SignatureBox>? placedSignatureBoxes,
    DocumentRequest? activeRequest,
    String? paymentStatus,
    bool? aadhaarVerified,
    bool? otpVerified,
  }) {
    return AppStateData(
      allRequests: allRequests ?? this.allRequests,
      currentDraftSignatories:
          currentDraftSignatories ?? this.currentDraftSignatories,
      currentDraftDocumentName:
          currentDraftDocumentName ?? this.currentDraftDocumentName,
      currentDraftDocumentSize:
          currentDraftDocumentSize ?? this.currentDraftDocumentSize,
      currentDraftDocumentDate:
          currentDraftDocumentDate ?? this.currentDraftDocumentDate,
      placedSignatureBoxes: placedSignatureBoxes ?? this.placedSignatureBoxes,
      activeRequest: activeRequest ?? this.activeRequest,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      aadhaarVerified: aadhaarVerified ?? this.aadhaarVerified,
      otpVerified: otpVerified ?? this.otpVerified,
    );
  }
}

class AppStateNotifier extends StateNotifier<AppStateData> {
  AppStateNotifier()
    : super(
        AppStateData(
          allRequests: [],
          currentDraftSignatories: [],
          placedSignatureBoxes: [],
        ),
      ) {
    _loadSampleData();
  }

  void _loadSampleData() {
    final robin = Signatory(
      id: '1',
      name: 'Robin D',
      company: 'Robin Tech',
      gender: 'Male',
      phone: '9876543210',
      email: 'robin@gmail.com',
    );
    final req1 = DocumentRequest(
      id: 'req_1',
      title: 'Robin D/Petition/01_July_2025',
      type: 'Petition',
      initiatorName: 'Vinayak Ram',
      createdDate: '01/Jul/2025',
      status: 'Pending',
      dateSigned: '--/--/----',
      signatories: [robin],
      signatureBoxes: [
        SignatureBox(
          signatoryId: '1',
          signatoryName: 'Robin D',
          x: 120,
          y: 350,
          pageIndex: 0,
        ),
      ],
      referenceNumber: '000085752257',
      amount: '4000',
    );

    final req2 = DocumentRequest(
      id: 'req_2',
      title: 'Robin D/Petition/01_July_2025',
      type: 'Petition',
      initiatorName: 'Vinayak Ram',
      createdDate: '12/Jul/2025',
      status: 'Pending',
      dateSigned: '--/--/----',
      signatories: [robin],
      signatureBoxes: [
        SignatureBox(
          signatoryId: '1',
          signatoryName: 'Robin D',
          x: 150,
          y: 400,
          pageIndex: 0,
        ),
      ],
      referenceNumber: '000085752258',
      amount: '1500',
    );

    final signedRequest = req1.copyWith(
      id: 'req_3',
      status: 'Signed',
      dateSigned: '21/Jul/2025',
    );
    final failedRequest = req2.copyWith(id: 'req_4', status: 'Failed');
    // The design includes three entries in each history state. Keeping sample
    // data at that density prevents the history UI from looking artificially
    // empty on its first launch.
    state = state.copyWith(
      allRequests: [
        req1,
        req2,
        req1.copyWith(id: 'req_5'),
        signedRequest,
        signedRequest.copyWith(id: 'req_6'),
        signedRequest.copyWith(id: 'req_7'),
        failedRequest,
        failedRequest.copyWith(id: 'req_8'),
      ],
    );
  }

  void resetDraft() {
    state = state.copyWith(
      currentDraftSignatories: [],
      currentDraftDocumentName: null,
      currentDraftDocumentSize: null,
      currentDraftDocumentDate: null,
      placedSignatureBoxes: [],
    );
  }

  void addDraftSignatory(Signatory signatory) {
    state = state.copyWith(
      currentDraftSignatories: [...state.currentDraftSignatories, signatory],
    );
  }

  void removeDraftSignatory(String id) {
    state = state.copyWith(
      currentDraftSignatories: state.currentDraftSignatories
          .where((s) => s.id != id)
          .toList(),
    );
  }

  void importDraftDocument(String name, String size, String date) {
    state = state.copyWith(
      currentDraftDocumentName: name,
      currentDraftDocumentSize: size,
      currentDraftDocumentDate: date,
    );
  }

  void addSignatureBox(SignatureBox box) {
    final exists = state.placedSignatureBoxes.any(
      (b) => b.signatoryId == box.signatoryId,
    );
    if (exists) {
      state = state.copyWith(
        placedSignatureBoxes: state.placedSignatureBoxes.map((b) {
          if (b.signatoryId == box.signatoryId) {
            return box;
          }
          return b;
        }).toList(),
      );
    } else {
      state = state.copyWith(
        placedSignatureBoxes: [...state.placedSignatureBoxes, box],
      );
    }
  }

  void updateSignatureBoxPosition(String signatoryId, double x, double y) {
    state = state.copyWith(
      placedSignatureBoxes: state.placedSignatureBoxes.map((b) {
        if (b.signatoryId == signatoryId) {
          return b.copyWith(x: x, y: y);
        }
        return b;
      }).toList(),
    );
  }

  void removeSignatureBox(String signatoryId) {
    state = state.copyWith(
      placedSignatureBoxes: state.placedSignatureBoxes
          .where((b) => b.signatoryId != signatoryId)
          .toList(),
    );
  }

  void submitDraftRequest() {
    final uuid = const Uuid().v4();
    final name = state.currentDraftDocumentName ?? 'Petition Document';
    final request = DocumentRequest(
      id: uuid,
      title: '${state.currentDraftSignatories.first.name}/$name/01_July_2025',
      type: name.contains('Vakalat') ? 'Vakalat' : 'Petition',
      initiatorName: 'Vinayak Ram',
      createdDate: '17/Jul/2026',
      status: 'Pending',
      dateSigned: '--/--/----',
      signatories: state.currentDraftSignatories,
      signatureBoxes: state.placedSignatureBoxes,
      referenceNumber: '00008575${(1000 + state.allRequests.length)}',
      amount: '4000',
    );

    state = state.copyWith(allRequests: [request, ...state.allRequests]);
  }

  void setActiveRequest(DocumentRequest request) {
    state = state.copyWith(
      activeRequest: request,
      paymentStatus: 'none',
      aadhaarVerified: false,
      otpVerified: false,
    );
  }

  void updatePaymentStatus(String status) {
    state = state.copyWith(paymentStatus: status);
    if (state.activeRequest != null) {
      final updated = state.activeRequest!.copyWith(
        amount: state.activeRequest!.amount,
      );
      state = state.copyWith(activeRequest: updated);
    }
  }

  void setAadhaarVerified(bool verified) {
    state = state.copyWith(aadhaarVerified: verified);
  }

  void setOtpVerified(bool verified) {
    state = state.copyWith(otpVerified: verified);
    if (verified && state.activeRequest != null) {
      final updated = state.activeRequest!.copyWith(
        status: 'Signed',
        dateSigned: '17/Jul/2026',
      );
      state = state.copyWith(
        activeRequest: updated,
        allRequests: state.allRequests.map((r) {
          if (r.id == updated.id) {
            return updated;
          }
          return r;
        }).toList(),
      );
    }
  }
}

final appStateProvider = StateNotifierProvider<AppStateNotifier, AppStateData>((
  ref,
) {
  return AppStateNotifier();
});
