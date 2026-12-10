import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/utils/image_storage.dart';
import 'package:wallet/utils/themes/app_theme.dart';

class TransactionDetailScreen extends StatefulWidget {
  final Map<String, dynamic> transaction;
  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  late Map<String, dynamic> transaction;
  @override
  void initState() {
    super.initState();
    transaction = widget.transaction;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorPalette.secondaryColor100,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          transaction['txAction']=='Paid' ? 'Payment To' : 'Payment From',
          style: Theme.of(context)
              .textTheme
              .bodyMedium!
              .copyWith(fontSize: 14.sp, color: Colors.black),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: MediaQuery.sizeOf(context).width,
                height: MediaQuery.sizeOf(context).height * 0.25,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      ImageStorage.snow,
                      height: MediaQuery.sizeOf(context).height * 0.18,
                    ),
                  ],
                ),
              ),
              Text(
                transaction['txParty'],
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium!
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(
                height: 20.h,
              ),
              
              Text(
                transaction['txAmount'],
                style: Theme.of(context).textTheme.displaySmall!.copyWith(
                    ),
              ),
              SizedBox(
                height: 20.h,
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 20.w),
                padding: EdgeInsets.symmetric(
                  horizontal: 10.h,
                  vertical: 10.h
                ),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5.r),
                    color: Colors.grey.shade300),
                child: Column(
                  children: [
                    _buildTitlebar('Paid with', 'BIX Points'),
                    _buildDivider(),
                    _buildTitlebar(
                        'Date / Time:', transaction['dateTime'].toString()),
                    _buildDivider(),
                    


                    _buildTitlebar('${transaction['txAction']} by:',
                        transaction['txParty'].toString()),
                    _buildDivider(),
                    _buildTitlebar('Transaction Nr',
                        transaction['txID'].toString()),
                        
                    
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  _buildTitlebar(String title, String value) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 12),
        ),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .bodyMedium!
              .copyWith(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  _buildDivider() {
    return Divider(
      height: 20.h,
    );
  }
}
