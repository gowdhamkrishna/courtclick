import 'package:flutter/material.dart';
import '../../../state/app_state.dart';
import 'add_case_button.dart';
import 'document_request_card.dart';

class DocumentRequestList extends StatelessWidget {
  final List<DocumentRequest> requests;

  const DocumentRequestList({
    Key? key,
    required this.requests,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: requests.length + 1,
      itemBuilder: (context, index) {
        if (index == requests.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 16.0, bottom: 32.0),
            child: const Center(child: AddCaseButton()),
          );
        }
        final request = requests[index];
        return DocumentRequestCard(
          request: request,
          index: index,
        );
      },
    );
  }
}
