import 'package:db_sqlf_lite/data/local/db_helper.dart';
import 'package:db_sqlf_lite/setting.dart';
import 'package:flutter/material.dart';
// import 'package:path/path.dart';

class Homepage extends StatefulWidget {
  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  DBHelper? dbHelper;
  List<Map<String, dynamic>> allNotes = [];       // to store the fetched data.

  var titleController = TextEditingController();
  var descController = TextEditingController();

  @override
  void initState() {
    // initstate are the cycle which runs once when the screen is created, so we cant handle this asynchronously. so we created the function
    super.initState();
    dbHelper = DBHelper.dbHelper;                 // getting the instance of the DBHelper class.
    getNotes();   
  }

  void getNotes() async {           // when getNotes is called, it will fetch the notes from the database and update the UI.
    allNotes = await dbHelper!.fetchNotes();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,           // adapt to theme changes
      appBar: AppBar(title: Text('Notes'),
      actions: [
        IconButton(
          icon: Icon(Icons.settings),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => Setting()),
            );
          },
        ),
      ],),
      body: allNotes.isNotEmpty ? ListView.builder(
              itemCount: allNotes.length,     // using itemcount means itembuilder will run equals to the allNotes length.
              itemBuilder: (_, index) {
                return ListTile(
                  title: Text(allNotes[index]["title"].isNotEmpty ? allNotes[index]['title'].toString() : "No Title",), // before ?, it will check if user left it empty or not. if not empty, it will show the title, else it will show "No Title"
                  subtitle: Text(allNotes[index]["desc"].isNotEmpty ? allNotes[index]['desc'].toString() : "No Text",), // means from allNotes list, get that index title and desc.
                  
                  onTap: () {
                    // open bottom sheet to edit the note
                    getBottomSSheet(note: allNotes[index]);
                  },
                  onLongPress: () {
                    // delete the note
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text('Delete Note'),
                          content: Text('Are you sure you want to delete this note?'),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop(); // close the dialog
                              },
                              child: Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                dbHelper!.delete(id: allNotes[index]['id'])
                                  .then((value) {
                                    print('Note Deleted Successfully');
                                    getNotes();                   // to refresh the list after deleting a note
                                    Navigator.of(context).pop();  // close the dialog
                                  })
                                  .catchError((error) {
                                    print('Failed to delete note: $error');
                                  });
                              },
                              child: Text('Delete'),
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            )
          : Center(child: Text('No Notes Found!')),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        foregroundColor: Colors.white,
        onPressed: () {
          getBottomSSheet();
        },
        child: Icon(Icons.add),
      ),
    );
  }

  void getBottomSSheet({Map<String, dynamic>? note}) {

    // if note is not null, it means we are editing an existing note. so we will pre-fill the text fields with the existing data.
    if (note != null) {
      titleController.text = note['title'];     /// for updating
      descController.text = note['desc'];
    } else {
      titleController.clear();
      descController.clear();
    }

    var size = MediaQuery.of(context).size;     // giivng the size of the bottom sheet
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (Context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            height: size.height * 0.6,      // 60% of the screen height
            width: double.infinity,
            padding: EdgeInsets.all(15),
            child: Column(
              children: [
                Text("Add Note",style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),),
                SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.arrow_back, size: 37),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 10,),    // move left by 10px
                      child: IconButton(
                        onPressed: () {
                          // save note here
                          var title = titleController.text;
                          var desc = descController.text;
                          if (title.isNotEmpty || desc.isNotEmpty) {      // checks if at least one field is filled
                            if (note == null) {      // if note is null, it means we are adding a new note
                              // ADD NOTE 
                              dbHelper!.addNote(myTitle: title, myDesc: desc)
                                .then((value) {
                                  print('Note Added Successfully');
                                  getNotes();                   // to refresh the list after adding a note
                                  Navigator.of(context,).pop(); // close the bottom sheet
                                  titleController.clear();      // clear the text fields
                                  descController.clear();
                                })
                                .catchError((error) {
                                  print('Failed to add note: $error');
                                });
                            }
                            else {                  // else, we are updating an existing note
                              // UPDATE EXISTING NOTE
                              dbHelper!.update(id: note['id'],newTitle: title, newDesc: desc)
                                .then((value) {
                                  print('Note Updated Successfully');
                                  getNotes();                   // to refresh the list after adding a note
                                  Navigator.of(context,).pop(); // close the bottom sheet
                                  titleController.clear();      // clear the text fields
                                  descController.clear();
                                })
                                .catchError((error) {
                                  print('Failed to add note: $error');
                                });
                            }
                            
                          }
                        },
                        icon: const Icon(Icons.check, size: 37),
                      ),
                    ),
                  ],
                ),
                Container(
                  width: double.infinity,
                  child: TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      // labelText: 'Title',
                      hintText: 'Title',
                      labelStyle: TextStyle(
                        color: Colors
                            .grey
                            .shade600, // <-- Label color when not focused
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: BorderSide(color: Colors.indigo),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                Container(
                  width: double.infinity,
                  child: TextField(
                    controller: descController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      // labelText: 'Start typing',
                      hintText: 'Start typing',
                      labelStyle: TextStyle(
                        color: Colors
                            .grey
                            .shade600, // <-- Label color when not focused
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: BorderSide(color: Colors.indigo),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
