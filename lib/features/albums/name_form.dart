import 'package:album_design/album_design.dart';
import 'package:material_ui/material_ui.dart';

/// 이름 하나를 받는 창. 저장하면 적은 글을, 그만두면 null을 돌려준다.
class NameForm extends StatefulWidget {
  const NameForm(this.initial, {super.key, required this.lines, required this.help});
  final String initial, help;
  final List<String> lines;
  @override
  State<NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<NameForm> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        BrokenText(widget.lines, style: Type.title),
        const SizedBox(height: Gap.lg),
        TextField(controller: _text, autofocus: true, maxLength: 20, style: Type.body.copyWith(color: context.c.ink), cursorColor: context.c.ink, textInputAction: TextInputAction.done, onSubmitted: (v) => Navigator.of(context).pop(v), decoration: InputDecoration(labelText: '이름', helperText: widget.help, helperMaxLines: 3, helperStyle: Type.small, counterText: '', enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.c.line)), focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.c.ink, width: 2)))),
        const SizedBox(height: Gap.lg),
        AlbumButton('저장', expand: true, onTap: () => Navigator.of(context).pop(_text.text)),
        const SizedBox(height: Gap.sm),
        AlbumButton('그만두기', kind: ButtonKind.outline, expand: true, onTap: () => Navigator.of(context).pop()),
      ]);
}
