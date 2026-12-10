import 'package:flutter/material.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/widgets/home/membership_screen.dart';

class ReceipeintButton extends StatelessWidget {
  const ReceipeintButton({super.key, this.onTap});
  final ValueChanged? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: () {
          FocusScope.of(context).unfocus();
          Route route = MaterialPageRoute(
              builder: (_) => Scaffold(
                    body: SafeArea(
                      child: Column(
                        children: [
                          AppBar(
                            leading: const SizedBox(),
                            flexibleSpace: Image.asset(
                              SharedResourcesManager.sharedResources_.header(),
                              fit: BoxFit.fill,
                              width: MediaQuery.sizeOf(context).width,
                            ),
                          ),
                          Expanded(
                              child: MemberShipScreen(
                            isReadOnly: true,
                            onTap: (_) {
                              onTap!(_);
                            },
                          )),
                        ],
                      ),
                    ),
                  ));
          Navigator.push(context, route);
        },
        child: const Icon(Icons.person_add));
  }
}
