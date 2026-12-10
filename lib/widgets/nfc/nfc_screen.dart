import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';

class NFCSCREEN extends StatefulWidget {
  const NFCSCREEN({super.key});

  @override
  State<NFCSCREEN> createState() => _NFCSCREENState();
}

class _NFCSCREENState extends State<NFCSCREEN> {
  String data = '';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        height: 1000,
        width: 400,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(data),
            Center(
              child: IconButton(
                  onPressed: () async {
                    bool isAvailable = await NfcManager.instance.isAvailable();
                    print(isAvailable);

                    // Start Session
                    NfcManager.instance.startSession(
                      onDiscovered: (NfcTag tag) async {
                        NfcManager.instance.stopSession();
                        print(tag.data);
                        data = tag.data.toString();
                        setState(() {
                          
                        });

                        // Do something with an NfcTag instance.
                      },
                      alertMessage: 'Please scan BIX card here',
                      invalidateAfterFirstRead: false,
                      onError: (NfcError _) async {
                        print("object ${_.message} ${_.type.name}");
                      },
                    );
                  },
                  icon: const Icon(
                    Icons.abc,
                    color: Colors.pink,
                  )),
            )
          ],
        ),
      ),
    );
  }
}
