import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../constants/app_constants.dart';
import '../../models/candidate_model.dart';

class CandidateService {
  static const Duration _writeTimeout = Duration(seconds: 10);

  CandidateService({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : firestore = firestore ?? FirebaseFirestore.instance,
        storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  Future<String> uploadResume({
    required String candidateId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final reference = storage.ref('resumes/$candidateId/$fileName');
    await reference.putData(
      bytes,
      SettableMetadata(contentType: 'application/pdf'),
    ).timeout(_writeTimeout);
    return reference.getDownloadURL();
  }

  Future<void> addCandidate(CandidateModel candidate) async {
    await firestore
        .collection(AppConstants.candidatesCollection)
        .doc(candidate.id)
      .set(candidate.toMap())
      .timeout(_writeTimeout);
  }

  Stream<List<CandidateModel>> getCandidates() {
    return firestore
        .collection(AppConstants.candidatesCollection)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map(
            (doc) => CandidateModel.fromMap({
              ...doc.data(),
              'id': doc.id,
            }),
          )
          .toList();
    });
  }
}
