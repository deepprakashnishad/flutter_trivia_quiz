import 'package:flash_trivia_quiz/utils/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/round_providers.dart';

class JoinRoundButton extends ConsumerWidget {
  final String roundId;
  final double entryFee;
  final String title;
  final bool isAlreadyJoined;
  final void Function(dynamic result)? onCompleted;

  const JoinRoundButton({
    required this.roundId,
    required this.entryFee,
    this.title = "Join",
    this.isAlreadyJoined = false,
    this.onCompleted,
    super.key
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final joiningRoundId = ref.watch(joiningRoundIdProvider);
    final isLoading = joiningRoundId == roundId;

    return GFButton(
      onPressed: isLoading? null: () async {
        if(isAlreadyJoined){
          onCompleted!("");
        }
        else{
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(title, style: GoogleFonts.poppins()
              ),
              content: Text('Entry Fee: $entryFee coins', style: GoogleFonts.poppins()),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel')),
                TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Join')),
              ],
            ),
          );
          if (confirm == true) {
            try {
              final result = await ref.read(joinRoundProvider({
                "roundId": roundId, "betAmount": entryFee}).future);

              ref.invalidate(joinedRoundsProvider);
              if (onCompleted != null) {
                onCompleted!(result); // ✅ Pass result to callback
              }
              showAwesomeSnackBar(
                  context,
                  "Successfully joined",
                  title: "Success",
                  contentType: MessageType.success,
                  actionLabel: null
              );
              // ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Successfully joined!")));
              // Navigate or refresh state
            } catch (e) {
              showAwesomeSnackBar(
                  context,
                  e.toString(),
                  title: "Error",
                  contentType: MessageType.failure,
                  actionLabel: null
              );
              // ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
            }
          }
        }
      },
      text: isLoading ? 'Joining...' : title,
      color: GFColors.PRIMARY,
      fullWidthButton: true,
      shape: GFButtonShape.pills,
    );
  }
}
