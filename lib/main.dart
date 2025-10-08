import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:notes/EditPage.dart';
import 'package:sqflite/sqflite.dart';

import 'dbHelper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main()
async {
  WidgetsFlutterBinding.ensureInitialized();

  // Desktop platforms ke liye initialize
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS)
  {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await dbHelper.createdb();

    runApp(MaterialApp(home: HomePage(),debugShowCheckedModeBanner: false,theme: ThemeData.dark().copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.black12, // Fix background color
        elevation: 0, // Shadow remove (optional)
        scrolledUnderElevation: 0, // Material 3 में scroll पर color shift रोकने के लिए
      ),textSelectionTheme: TextSelectionThemeData(
    selectionHandleColor: Colors.white, // 👈 ye purple drop ka color badlega
  ),),),);
}
class HomePage extends StatefulWidget
{
  HomePage({super.key});

  static Database? myDB;

  static Future<List<Map<String, dynamic>>> getdata() async
  {
    // 🔹 Step 1: Ensure database is open
    if (myDB == null)
    {
      myDB = await dbHelper.createdb(); // agar null hai to open karlo
    }

    // 🔹 Step 2: Correct SQL query likho
    // Pehle aapka query galat tha: "select * from user where id"
    // Usme WHERE condition incomplete thi (crash cause bhi ho sakta tha)
    const String query = "SELECT * FROM user";

    // 🔹 Step 3: Fetch data
    final result = await myDB!.rawQuery(query);

    // 🔹 Step 4: Assign to static list (optional)
    data = result;

    print("📋 Total rows fetched: ${result.length}");
    return result;
  }


  static List data = [];

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
{

  List _data = [];
  String str = '';
  bool isswitch = false;

  Future<void> loadData() async
  {
    _data = await HomePage.getdata();
    print('_data = ${_data}');
    setState(() {});

  }

  @override
  void initState()
  {
    // TODO: implement initState
    super.initState();

    loadData();

  }

  @override
  Widget build(BuildContext context)
  {
      return Scaffold(floatingActionButton: Padding(padding: EdgeInsets.only(right: 20,bottom: 20),child: Tooltip(child: FloatingActionButton(onPressed: () async {

        str = 'Add New Notes';
        final result = await Navigator.of(context).push(
          PageRouteBuilder(
            transitionDuration: Duration(milliseconds: 200),
            pageBuilder: (context, animation, secondaryAnimation) => Editpage(str,-1),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = Offset(1.0, 0.0); // Start from right
              const end = Offset.zero;
              const curve = Curves.decelerate;

              final tween =
              Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              final offsetAnimation = animation.drive(tween);

              return SlideTransition(
                position: offsetAnimation,
                child: child,
              );
            },
          ),
        );

        if (result == true)
        {
          // 👇 Database se data reload karo
          await loadData();
        }

        setState(() {

        });
      },child: Icon(CupertinoIcons.plus),),message: 'Add',),),appBar: AppBar(title: Container(height: 50,child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [Flexible(child: Padding(padding: EdgeInsets.only(left:20),child: Row(children: [Flexible(child: Icon(Icons.book),),SizedBox(width: 5,),Flexible(child: Text('Your Notes'))],),),),],),),automaticallyImplyLeading: false,),body: _data.isEmpty ? Center(child: Text('No Notes Founds!'),) : CustomScrollView(slivers: [SliverList(delegate: SliverChildBuilderDelegate((context, index) {
        return Slidable(endActionPane: ActionPane(
          motion: const DrawerMotion(), // Slide animation type
          children: [
            SlidableAction(
              onPressed: (context) async {

                if(mounted)
                {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Notes Deleted: ${_data[index]['name']}',style: TextStyle(color: Colors.white),overflow: TextOverflow.ellipsis,),backgroundColor: Colors.white10,),
                  );
                }
                await dbHelper.delete(_data[index]['id']);
                await loadData();

              },
              backgroundColor: Colors.white12,
              borderRadius: BorderRadius.all(Radius.circular(12)),
              icon: Icons.delete,foregroundColor: CupertinoColors.white,
              label: 'Delete',
            ),
            SlidableAction(
              onPressed: (context) async {

                str = 'Update Your Notes';
                print("Edit clicked on card $index");
                final result = await Navigator.of(context).push(
                  PageRouteBuilder(
                    transitionDuration: Duration(milliseconds: 200),
                    pageBuilder: (context, animation, secondaryAnimation) => Editpage(str,index),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      const begin = Offset(1.0, 0.0); // Start from right
                      const end = Offset.zero;
                      const curve = Curves.decelerate;

                      final tween =
                      Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                      final offsetAnimation = animation.drive(tween);

                      return SlideTransition(
                        position: offsetAnimation,
                        child: child,
                      );
                    },
                  ),
                );

                if (result == true)
                {
                  // 👇 Database se data reload karo
                  await loadData();
                }

              },
              backgroundColor: Colors.white12,
              borderRadius: BorderRadius.all(Radius.circular(12)),
              icon: Icons.edit,foregroundColor: CupertinoColors.white,
              label: 'Edit',
            ),
          ],
        ),child: InkWell(borderRadius: BorderRadius.circular(12),onTap: () async {

          str = 'Update Your Notes';

          final result = await Navigator.of(context).push(
            PageRouteBuilder(
              transitionDuration: Duration(milliseconds: 200),
              pageBuilder: (context, animation, secondaryAnimation) => Editpage(str,index),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                const begin = Offset(1.0, 0.0); // Start from right
                const end = Offset.zero;
                const curve = Curves.decelerate;

                final tween =
                Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                final offsetAnimation = animation.drive(tween);

                return SlideTransition(
                  position: offsetAnimation,
                  child: child,
                );
              },
            ),
          );

          if (result == true) {
            // 👇 Database se data reload karo
            await loadData();
          }

          setState(() {

          });
        },child: GestureDetector(child: Card(child: ListTile(title: Text('${_data[index]['name']}',maxLines: 1,overflow: TextOverflow.ellipsis,),subtitle: Text('${_data[index]['time']}'),),),onSecondaryTapDown: (details) {
          _showPopupMenu(context, details.globalPosition, index);
        },

          // 📱 Optional: Long-press (for touch devices)
          onLongPressStart: (details) {
            _showPopupMenu(context, details.globalPosition, index);
          },),),);
      },childCount: _data.length),),],),);
  }

  /// 🔹 Popup menu function
  void _showPopupMenu(BuildContext context, Offset position, int index) async
  {
    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      items: const [
        PopupMenuItem(value: 'edit', child: Text('✏️ Edit')),
        PopupMenuItem(value: 'delete', child: Text('🗑 Delete')),
      ],
    );

    if (selected == 'edit')
    {
      str = 'Update Your Notes';
      print("Edit clicked on card $index");
      final result = await Navigator.of(context).push(
        PageRouteBuilder(
          transitionDuration: Duration(milliseconds: 200),
          pageBuilder: (context, animation, secondaryAnimation) => Editpage(str,index),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0); // Start from right
            const end = Offset.zero;
            const curve = Curves.decelerate;

            final tween =
            Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            final offsetAnimation = animation.drive(tween);

            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        ),
      );

      if (result == true)
      {
        // 👇 Database se data reload karo
        await loadData();
      }

    }
    else if (selected == 'delete')
    {

      if(mounted)
        {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Notes Deleted: ${_data[index]['name']}',style: TextStyle(color: Colors.white),overflow: TextOverflow.ellipsis,),backgroundColor: Colors.white10,),
          );
        }
      await dbHelper.delete(_data[index]['id']);
      await loadData();

      print("Delete clicked on card $index");
    }
  }

}
