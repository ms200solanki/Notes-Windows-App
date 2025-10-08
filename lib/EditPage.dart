import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notes/dbHelper.dart';
import 'package:notes/main.dart';

class Editpage extends StatefulWidget
{
  String str;
  int index;
  Editpage(this.str,this.index,{super.key});

  @override
  State<Editpage> createState() => _EditpageState();
}

class _EditpageState extends State<Editpage>
{
  TextEditingController textcontroller = TextEditingController();
  TextEditingController controller = TextEditingController();
  bool hasText = false;

  @override
  void initState()
  {
    // TODO: implement initState
    super.initState();

    if(widget.str=='Update Your Notes')
    {
      textcontroller.text=HomePage.data[widget.index]['name'];
      controller.text=HomePage.data[widget.index]['name'];
      hasText=true;
    }

    textcontroller.addListener(() {
      setState(() {
        hasText = textcontroller.text.isNotEmpty;
      });
    });

    RawKeyboard.instance.addListener(_handleEnter);
    RawKeyboard.instance.addListener(_handleEsc);

  }

  void _handleEnter(RawKeyEvent event)
  async {

    if (event is RawKeyDownEvent &&
        event.isControlPressed && // Ctrl key pressed
        event.logicalKey == LogicalKeyboardKey.keyS)
    {
      if(textcontroller.text != controller.text && textcontroller.text.isNotEmpty)
        {
          if (!mounted) return;
          if(widget.str=='Update Your Notes')
          {
            dbHelper.update(textcontroller.text, HomePage.data[widget.index]['id']);

            // Navigator.of(context).push(
            //   PageRouteBuilder(
            //     transitionDuration: Duration(milliseconds: 200),
            //     pageBuilder: (context, animation, secondaryAnimation) => HomePage(),
            //     transitionsBuilder: (context, animation, secondaryAnimation, child) {
            //       const begin = Offset(1.0, 0.0); // Start from right
            //       const end = Offset.zero;
            //       const curve = Curves.decelerate;
            //
            //       final tween =
            //       Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            //       final offsetAnimation = animation.drive(tween);
            //
            //       return SlideTransition(
            //         position: offsetAnimation,
            //         child: child,
            //       );
            //     },
            //   ),
            // );

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Notes Updated',style: TextStyle(color: Colors.white),),backgroundColor: Colors.white10,),
            );
            Navigator.pop(context, true);
          }
          else if(widget.str=='Add New Notes')
          {
            bool ans = await dbHelper.adddata(textcontroller.text);

            if(ans)
            {

              print('Data length = ${HomePage.data.length}');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Notes Created',style: TextStyle(color: Colors.white),),backgroundColor: Colors.white10,),
              );
              Navigator.pop(context, true);
            }
            else
            {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed!',style: TextStyle(color: Colors.white),),backgroundColor: Colors.white10,),
              );
            }
          }

          setState(() {

          });
        }
      else
        {
          print('hello!');
        }
    }
  }

  void _handleEsc(RawKeyEvent event)
  async {

    if (event is RawKeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape)
    {
      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context)
  {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.str}'),
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 10),
            child: Tooltip(
              child: IconButton(onPressed: textcontroller.text.isEmpty || textcontroller.text == controller.text ? null : () async
              {

                if(widget.str=='Update Your Notes')
                {
                  dbHelper.update(textcontroller.text, HomePage.data[widget.index]['id']);

                  // Navigator.of(context).push(
                  //   PageRouteBuilder(
                  //     transitionDuration: Duration(milliseconds: 200),
                  //     pageBuilder: (context, animation, secondaryAnimation) => HomePage(),
                  //     transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  //       const begin = Offset(1.0, 0.0); // Start from right
                  //       const end = Offset.zero;
                  //       const curve = Curves.decelerate;
                  //
                  //       final tween =
                  //       Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                  //       final offsetAnimation = animation.drive(tween);
                  //
                  //       return SlideTransition(
                  //         position: offsetAnimation,
                  //         child: child,
                  //       );
                  //     },
                  //   ),
                  // );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Notes Updated',style: TextStyle(color: Colors.white),),backgroundColor: Colors.white10,),
                  );
                  Navigator.pop(context, true);
                }
                else if(widget.str=='Add New Notes')
                {
                  bool ans = await dbHelper.adddata(textcontroller.text);

                  if(ans)
                  {

                    print('Data length = ${HomePage.data.length}');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Notes Created',style: TextStyle(color: Colors.white),),backgroundColor: Colors.white10,),
                    );
                    Navigator.pop(context, true);
                  }
                  else
                  {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed!',style: TextStyle(color: Colors.white),),backgroundColor: Colors.white10,),
                    );
                  }
                }



                setState(() {

                });
              }, icon: Icon(Icons.save)),
              message: 'Save+Ctrl+S',
            ),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.only(left: 10, right: 10, bottom: 10),
          child: Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: TextField(autofocus: true,
              controller: textcontroller,
              maxLines: null,
              cursorColor: Colors.white,
              decoration: InputDecoration(
                hintText: 'Write your note here...',
                hintStyle: TextStyle(color: Colors.white),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
