import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mac_store_app/global_variable.dart';
import 'package:mac_store_app/views/screens/detail/screens/widgets/paypal_webview_screen.dart';

class PaypalPaymentController {
  Future<String?> createPayment(BuildContext context, double amount) async {
    try {
      final response = await http.post(
        Uri.parse('$uri/api/paypal/create-payment'),
        body: jsonEncode({'amount': amount}),
        headers: <String, String>{
          "Content-Type": "application/json; charset=UTF-8",
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final approvalUrl = data['approvalUrl'] as String?;
        if (approvalUrl != null) {
          //
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) {
                return PaymentWebViewScreen(url: approvalUrl);
              },
            ),
          );

          return approvalUrl;
        }
      } else {
        final error = jsonDecode(response.body)['error'];
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }

    return null;
  }
}
