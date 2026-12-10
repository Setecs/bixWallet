// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:wallet/utils/themes/app_theme.dart';
// import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';

// class ServerLogin extends StatefulWidget {
//   const ServerLogin({super.key});

//   @override
//   State<ServerLogin> createState() => _ServerLoginState();
// }

// class _ServerLoginState extends State<ServerLogin> {
//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//         padding: EdgeInsets.symmetric(horizontal: 20.w),
//         child: SizedBox(
//           width: MediaQuery.sizeOf(context).width-40.w,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               SizedBox(
//                 height: 30.h,
//               ),
//               Text(
//                 "Login using QR",
//                 style: Theme.of(context)
//                     .textTheme
//                     .bodyMedium!
//                     .copyWith(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               SizedBox(
//                 height: 20.h,
//               ),
//               Text("Login to remote Web Server using QR code"),
              
//             ]),
//         )
//     );
//   }

//   _addActions() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//       children: [
//         _buildButtton1(
//           'OK',
//           () => _handleNext(),
//         ),
//         _buildButtton1(
//           'Cancel',
//           () => widget.onTap(),
//         )
//       ],
//     );
//   }

  

//   _buildButtton1(String title, GestureTapCallback onTap) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         height: 30.h,
//         width: (MediaQuery.sizeOf(context).width - 80) / 2,
//         decoration: BoxDecoration(
//           color: ColorPalette.primaryColor100,
//           borderRadius: BorderRadius.circular(5.r),
//           border: Border.all(color: ColorPalette.primaryColor100),
//         ),
//         child: Center(
//           child: Text(
//             title,
//             style: Theme.of(context)
//                 .textTheme
//                 .bodyMedium!
//                 .copyWith(color: Colors.white, fontWeight: FontWeight.bold),
//           ),
//         ),
//       ),
//     );
//   }

// }