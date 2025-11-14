import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Management System',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.transparent,
        ),
      ),
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ===================== VALIDATION UTILITIES =====================

class ValidationUtils {
  // Only letters and spaces allowed
  static String onlyLetters(String input) {
    return input.replaceAll(RegExp(r'[^a-zA-Z\s]'), '');
  }

  // Only numbers allowed
  static String onlyNumbers(String input) {
    return input.replaceAll(RegExp(r'[^0-9]'), '');
  }

  // Validate name field
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    if (value.contains(RegExp(r'[0-9]'))) {
      return 'Numbers are not allowed';
    }
    if (value.length < 2) {
      return 'Enter at least 2 characters';
    }
    return null;
  }

  // Validate number field (must be > 0)
  static String? validatePositiveNumber(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    try {
      int num = int.parse(value);
      if (num < 1) {
        return '$fieldName must be greater than 0';
      }
    } catch (e) {
      return 'Please enter a valid number';
    }
    return null;
  }

  // Validate year field (1-4)
  static String? validateYear(String? value) {
    if (value == null || value.isEmpty) {
      return 'Year is required';
    }
    try {
      int year = int.parse(value);
      if (year < 1 || year > 4) {
        return 'Year must be between 1 and 4';
      }
    } catch (e) {
      return 'Please enter a valid number';
    }
    return null;
  }

  // Validate optional field
  static String? validateOptional(String? value) {
    if (value != null && value.isNotEmpty && value.contains(RegExp(r'[a-zA-Z]'))) {
      return 'Only numbers allowed';
    }
    return null;
  }
}

// ===================== MODELS =====================

class Student {
  final int sid;
  final String sname;
  final int dept;
  final int year;
  final int courseA;
  final int? courseB;
  final int? courseC;

  Student({
    required this.sid,
    required this.sname,
    required this.dept,
    required this.year,
    required this.courseA,
    this.courseB,
    this.courseC,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      sid: json['sid'],
      sname: json['sname'] ?? '',
      dept: json['dept'] ?? 0,
      year: json['year'] ?? 0,
      courseA: json['courseA'] ?? 0,
      courseB: json['courseB'],
      courseC: json['courseC'],
    );
  }

  Map<String, dynamic> toJson() => {
    'sid': sid,
    'sname': sname,
    'dept': dept,
    'year': year,
    'courseA': courseA,
    'courseB': courseB,
    'courseC': courseC,
  };
}

class Faculty {
  final int fid;
  final String fname;
  final int course;
  final int dept;
  final int classRoom;

  Faculty({
    required this.fid,
    required this.fname,
    required this.course,
    required this.dept,
    required this.classRoom,
  });

  factory Faculty.fromJson(Map<String, dynamic> json) {
    return Faculty(
      fid: json['fid'],
      fname: json['fname'] ?? '',
      course: json['course'] ?? 0,
      dept: json['dept'] ?? 0,
      classRoom: json['classRoom'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'fid': fid,
    'fname': fname,
    'course': course,
    'dept': dept,
    'classRoom': classRoom,
  };
}

class Course {
  final int cid;
  final String cname;
  final String faculty;
  final int credit;
  final int noEnrolled;

  Course({
    required this.cid,
    required this.cname,
    required this.faculty,
    required this.credit,
    required this.noEnrolled,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      cid: json['cid'],
      cname: json['cname'] ?? '',
      faculty: json['faculty'] ?? '',
      credit: json['credit'] ?? 0,
      noEnrolled: json['noEnrolled'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'cid': cid,
    'cname': cname,
    'faculty': faculty,
    'credit': credit,
    'noEnrolled': noEnrolled,
    'type': null,
    'slot': null,
  };
}

// ===================== API SERVICE =====================

class ApiService {
  static const String baseUrl = "http://192.168.0.8:8080/api";

  // STUDENT APIs
  static Future<List<Student>> getStudents() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/students'));
      if (res.statusCode == 200) {
        List data = jsonDecode(res.body);
        return data.map((e) => Student.fromJson(e)).toList();
      }
      throw Exception('Failed to load students');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<Student> getStudentById(int sid) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/students/$sid'));
      if (res.statusCode == 200) {
        return Student.fromJson(jsonDecode(res.body));
      }
      throw Exception('Failed to load student');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<void> addStudent(Student student) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/students'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(student.toJson()),
      );
      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception('Failed to add student');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<void> updateStudent(Student student) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/students/${student.sid}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(student.toJson()),
      );
      if (res.statusCode != 200) {
        throw Exception('Failed to update student');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<void> deleteStudent(int sid) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/students/$sid'));
      if (res.statusCode != 200) {
        throw Exception('Failed to delete student');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // FACULTY APIs
  static Future<List<Faculty>> getFaculty() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/faculty'));
      if (res.statusCode == 200) {
        List data = jsonDecode(res.body);
        return data.map((e) => Faculty.fromJson(e)).toList();
      }
      throw Exception('Failed to load faculty');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<Faculty> getFacultyById(int fid) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/faculty/$fid'));
      if (res.statusCode == 200) {
        return Faculty.fromJson(jsonDecode(res.body));
      }
      throw Exception('Failed to load faculty');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<void> addFaculty(Faculty faculty) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/faculty'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(faculty.toJson()),
      );
      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception('Failed to add faculty');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<void> updateFaculty(Faculty faculty) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/faculty/${faculty.fid}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(faculty.toJson()),
      );
      if (res.statusCode != 200) {
        throw Exception('Failed to update faculty');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<void> deleteFaculty(int fid) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/faculty/$fid'));
      if (res.statusCode != 200) {
        throw Exception('Failed to delete faculty');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // COURSE APIs
  static Future<List<Course>> getCourses() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/courses'));
      if (res.statusCode == 200) {
        List data = jsonDecode(res.body);
        return data.map((e) => Course.fromJson(e)).toList();
      }
      throw Exception('Failed to load courses');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<Course> getCourseById(int cid) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/courses/$cid'));
      if (res.statusCode == 200) {
        return Course.fromJson(jsonDecode(res.body));
      }
      throw Exception('Failed to load course');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<void> addCourse(Course course) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/courses'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(course.toJson()),
      );
      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception('Failed to add course');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<void> updateCourse(Course course) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/courses/${course.cid}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(course.toJson()),
      );
      if (res.statusCode != 200) {
        throw Exception('Failed to update course');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<void> deleteCourse(int cid) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/courses/$cid'));
      if (res.statusCode != 200) {
        throw Exception('Failed to delete course');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}

// ===================== MAIN SCREEN =====================

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const StudentScreen(),
      const FacultyScreen(),
      const CourseScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Students',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Faculty',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book),
            label: 'Courses',
          ),
        ],
      ),
    );
  }
}

// ===================== STUDENT SCREEN =====================

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  late Future<List<Student>> _studentsFuture;
  late Future<List<Course>> _coursesFuture;

  @override
  void initState() {
    super.initState();
    _studentsFuture = ApiService.getStudents();
    _coursesFuture = ApiService.getCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Students",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: FloatingActionButton(
              mini: true,
              onPressed: () => _showAddStudentDialog(),
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Student>>(
        future: _studentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.school, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'No students found',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add a new student to get started',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _studentsFuture = ApiService.getStudents();
              });
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.length,
              itemBuilder: (_, index) {
                Student student = snapshot.data![index];
                return _buildStudentCard(student);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildStudentCard(Student student) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showStudentDetails(student),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.deepPurple[100],
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        student.sname[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple[700],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.sname,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${student.sid}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text('Year ${student.year}'),
                    backgroundColor: Colors.deepPurple[100],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Dept: ${student.dept}',
                      style: const TextStyle(fontSize: 13)),
                  Text(
                      'Courses: ${[student.courseA, student.courseB, student.courseC].where((c) => c != null && c != 0).length}',
                      style: const TextStyle(fontSize: 13)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: () => _showEditStudentDialog(student),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                    onPressed: () => _confirmDelete(student.sid),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStudentDetails(Student student) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => FutureBuilder<List<Course>>(
        future: _coursesFuture,
        builder: (context, courseSnapshot) {
          if (!courseSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final courses = courseSnapshot.data!;
          final courseA = courses.firstWhere(
            (c) => c.cid == student.courseA,
            orElse: () => Course(
              cid: 0,
              cname: 'N/A',
              faculty: 'N/A',
              credit: 0,
              noEnrolled: 0,
            ),
          );
          final courseB = student.courseB != null
              ? courses.firstWhere(
                  (c) => c.cid == student.courseB,
                  orElse: () => Course(
                    cid: 0,
                    cname: 'Not Selected',
                    faculty: 'N/A',
                    credit: 0,
                    noEnrolled: 0,
                  ),
                )
              : Course(
                  cid: 0,
                  cname: 'Not Selected',
                  faculty: 'N/A',
                  credit: 0,
                  noEnrolled: 0,
                );
          final courseC = student.courseC != null
              ? courses.firstWhere(
                  (c) => c.cid == student.courseC,
                  orElse: () => Course(
                    cid: 0,
                    cname: 'Not Selected',
                    faculty: 'N/A',
                    credit: 0,
                    noEnrolled: 0,
                  ),
                )
              : Course(
                  cid: 0,
                  cname: 'Not Selected',
                  faculty: 'N/A',
                  credit: 0,
                  noEnrolled: 0,
                );

          return DraggableScrollableSheet(
            expand: false,
            builder: (context, scrollController) => SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.deepPurple[100],
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                student.sname[0].toUpperCase(),
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple[700],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            student.sname,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID: ${student.sid}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildDetailCard(
                      'Student Information',
                      [
                        _buildDetailItem('Name', student.sname),
                        _buildDetailItem('ID', student.sid.toString()),
                        _buildDetailItem('Department', student.dept.toString()),
                        _buildDetailItem('Year', 'Year ${student.year}'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildDetailCard(
                      'Enrolled Courses',
                      [
                        _buildCourseItem('Course A', courseA),
                        _buildCourseItem('Course B', courseB),
                        _buildCourseItem('Course C', courseC),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailCard(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseItem(String label, Course course) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.deepPurple[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.cname,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                if (course.cid != 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Faculty: ${course.faculty}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        '${course.credit} Credits',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ]
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _showAddStudentDialog() {
    final sidController = TextEditingController();
    final snameController = TextEditingController();
    final deptController = TextEditingController();
    final yearController = TextEditingController();
    int? selectedCourseA;
    int? selectedCourseB;
    int? selectedCourseC;
    String? validationError;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Add Student"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (validationError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        validationError!,
                        style: TextStyle(
                          color: Colors.red[700],
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                TextField(
                  controller: sidController,
                  decoration: InputDecoration(
                    labelText: "Student ID *",
                    hintText: "e.g., 12345",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: snameController,
                  decoration: InputDecoration(
                    labelText: "Student Name *",
                    hintText: "e.g., John Doe",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deptController,
                  decoration: InputDecoration(
                    labelText: "Department ID *",
                    hintText: "e.g., 101",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: yearController,
                  decoration: InputDecoration(
                    labelText: "Year (1-4) *",
                    hintText: "e.g., 1",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Course>>(
                  future: _coursesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      return DropdownButtonFormField<int>(
                        value: selectedCourseA,
                        decoration: InputDecoration(
                          labelText: "Select Course A *",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorText: selectedCourseA == null ? "Required" : null,
                        ),
                        hint: const Text("Choose a course"),
                        items: snapshot.data!.map((course) {
                          return DropdownMenuItem(
                            value: course.cid,
                            child: Text(course.cname),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedCourseA = value;
                            validationError = null;
                          });
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Course>>(
                  future: _coursesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      return DropdownButtonFormField<int>(
                        value: selectedCourseB,
                        decoration: InputDecoration(
                          labelText: "Select Course B",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        hint: const Text("Optional"),
                        items: [
                          const DropdownMenuItem(
                            value: 0,
                            child: Text("Skip"),
                          ),
                          ...snapshot.data!.map((course) {
                            return DropdownMenuItem(
                              value: course.cid,
                              child: Text(course.cname),
                            );
                          }).toList(),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedCourseB = value == 0 ? null : value;
                            validationError = null;
                          });
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Course>>(
                  future: _coursesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      return DropdownButtonFormField<int>(
                        value: selectedCourseC,
                        decoration: InputDecoration(
                          labelText: "Select Course C",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        hint: const Text("Optional"),
                        items: [
                          const DropdownMenuItem(
                            value: 0,
                            child: Text("Skip"),
                          ),
                          ...snapshot.data!.map((course) {
                            return DropdownMenuItem(
                              value: course.cid,
                              child: Text(course.cname),
                            );
                          }).toList(),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedCourseC = value == 0 ? null : value;
                            validationError = null;
                          });
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  validationError = null;
                });

                if (sidController.text.isEmpty) {
                  setState(() {
                    validationError = "Student ID is required";
                  });
                  return;
                }

                String? sidError = ValidationUtils.validatePositiveNumber(sidController.text, "Student ID");
                if (sidError != null) {
                  setState(() {
                    validationError = sidError;
                  });
                  return;
                }

                if (snameController.text.isEmpty) {
                  setState(() {
                    validationError = "Student Name is required";
                  });
                  return;
                }
                if (ValidationUtils.validateName(snameController.text) != null) {
                  setState(() {
                    validationError = "Name must contain only letters";
                  });
                  return;
                }
                if (deptController.text.isEmpty) {
                  setState(() {
                    validationError = "Department ID is required";
                  });
                  return;
                }

                String? deptError = ValidationUtils.validatePositiveNumber(deptController.text, "Department ID");
                if (deptError != null) {
                  setState(() {
                    validationError = deptError;
                  });
                  return;
                }

                if (yearController.text.isEmpty) {
                  setState(() {
                    validationError = "Year is required";
                  });
                  return;
                }

                String? yearError = ValidationUtils.validateYear(yearController.text);
                if (yearError != null) {
                  setState(() {
                    validationError = yearError;
                  });
                  return;
                }

                if (selectedCourseA == null) {
                  setState(() {
                    validationError = "Course A is required";
                  });
                  return;
                }

                try {
                  final student = Student(
                    sid: int.parse(sidController.text),
                    sname: snameController.text,
                    dept: int.parse(deptController.text),
                    year: int.parse(yearController.text),
                    courseA: selectedCourseA!,
                    courseB: selectedCourseB,
                    courseC: selectedCourseC,
                  );
                  await ApiService.addStudent(student);
                  Navigator.pop(context);
                  setState(() {
                    _studentsFuture = ApiService.getStudents();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Student added successfully')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text("Add"),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditStudentDialog(Student student) {
    final snameController = TextEditingController(text: student.sname);
    final deptController = TextEditingController(text: student.dept.toString());
    final yearController = TextEditingController(text: student.year.toString());
    int? selectedCourseA = student.courseA;
    int? selectedCourseB = student.courseB;
    int? selectedCourseC = student.courseC;
    String? validationError;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Edit Student"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (validationError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        validationError!,
                        style: TextStyle(
                          color: Colors.red[700],
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                TextField(
                  controller: snameController,
                  decoration: InputDecoration(
                    labelText: "Student Name *",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deptController,
                  decoration: InputDecoration(
                    labelText: "Department ID *",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: yearController,
                  decoration: InputDecoration(
                    labelText: "Year (1-4) *",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Course>>(
                  future: _coursesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      return DropdownButtonFormField<int>(
                        value: selectedCourseA,
                        decoration: InputDecoration(
                          labelText: "Select Course A *",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorText: selectedCourseA == null ? "Required" : null,
                        ),
                        items: snapshot.data!.map((course) {
                          return DropdownMenuItem(
                            value: course.cid,
                            child: Text(course.cname),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedCourseA = value;
                            validationError = null;
                          });
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Course>>(
                  future: _coursesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      return DropdownButtonFormField<int>(
                        value: selectedCourseB ?? 0,
                        decoration: InputDecoration(
                          labelText: "Select Course B",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: 0,
                            child: Text("Skip"),
                          ),
                          ...snapshot.data!.map((course) {
                            return DropdownMenuItem(
                              value: course.cid,
                              child: Text(course.cname),
                            );
                          }).toList(),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedCourseB = value == 0 ? null : value;
                            validationError = null;
                          });
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Course>>(
                  future: _coursesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      return DropdownButtonFormField<int>(
                        value: selectedCourseC ?? 0,
                        decoration: InputDecoration(
                          labelText: "Select Course C",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: 0,
                            child: Text("Skip"),
                          ),
                          ...snapshot.data!.map((course) {
                            return DropdownMenuItem(
                              value: course.cid,
                              child: Text(course.cname),
                            );
                          }).toList(),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedCourseC = value == 0 ? null : value;
                            validationError = null;
                          });
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  validationError = null;
                });

                if (snameController.text.isEmpty) {
                  setState(() {
                    validationError = "Student Name is required";
                  });
                  return;
                }
                if (ValidationUtils.validateName(snameController.text) != null) {
                  setState(() {
                    validationError = "Name must contain only letters";
                  });
                  return;
                }
                if (deptController.text.isEmpty) {
                  setState(() {
                    validationError = "Department ID is required";
                  });
                  return;
                }

                String? deptError = ValidationUtils.validatePositiveNumber(deptController.text, "Department ID");
                if (deptError != null) {
                  setState(() {
                    validationError = deptError;
                  });
                  return;
                }

                if (yearController.text.isEmpty) {
                  setState(() {
                    validationError = "Year is required";
                  });
                  return;
                }

                String? yearError = ValidationUtils.validateYear(yearController.text);
                if (yearError != null) {
                  setState(() {
                    validationError = yearError;
                  });
                  return;
                }

                if (selectedCourseA == null) {
                  setState(() {
                    validationError = "Course A is required";
                  });
                  return;
                }

                try {
                  final updatedStudent = Student(
                    sid: student.sid,
                    sname: snameController.text,
                    dept: int.parse(deptController.text),
                    year: int.parse(yearController.text),
                    courseA: selectedCourseA!,
                    courseB: selectedCourseB,
                    courseC: selectedCourseC,
                  );
                  await ApiService.updateStudent(updatedStudent);
                  Navigator.pop(context);
                  setState(() {
                    _studentsFuture = ApiService.getStudents();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Student updated successfully')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text("Update"),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(int sid) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Student'),
        content: const Text('Are you sure you want to delete this student?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ApiService.deleteStudent(sid);
                Navigator.pop(context);
                setState(() {
                  _studentsFuture = ApiService.getStudents();
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Student deleted successfully')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== FACULTY SCREEN =====================

class FacultyScreen extends StatefulWidget {
  const FacultyScreen({super.key});

  @override
  State<FacultyScreen> createState() => _FacultyScreenState();
}

class _FacultyScreenState extends State<FacultyScreen> {
  late Future<List<Faculty>> _facultyFuture;
  late Future<List<Course>> _coursesFuture;

  @override
  void initState() {
    super.initState();
    _facultyFuture = ApiService.getFaculty();
    _coursesFuture = ApiService.getCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Faculty",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: FloatingActionButton(
              mini: true,
              onPressed: () => _showAddFacultyDialog(),
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Faculty>>(
        future: _facultyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'No faculty found',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _facultyFuture = ApiService.getFaculty();
              });
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.length,
              itemBuilder: (_, index) {
                Faculty faculty = snapshot.data![index];
                return _buildFacultyCard(faculty);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildFacultyCard(Faculty faculty) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showFacultyDetails(faculty),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.orange[100],
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        faculty.fname[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[700],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          faculty.fname,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${faculty.fid}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text('Room ${faculty.classRoom}'),
                    backgroundColor: Colors.orange[100],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Dept: ${faculty.dept}',
                      style: const TextStyle(fontSize: 13)),
                  Text('Course: ${faculty.course}',
                      style: const TextStyle(fontSize: 13)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: () => _showEditFacultyDialog(faculty),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                    onPressed: () => _confirmDeleteFaculty(faculty.fid),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFacultyDetails(Faculty faculty) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => FutureBuilder<List<Course>>(
        future: _coursesFuture,
        builder: (context, courseSnapshot) {
          if (!courseSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final courses = courseSnapshot.data!;
          final course = courses.firstWhere(
            (c) => c.cid == faculty.course,
            orElse: () => Course(
              cid: 0,
              cname: 'N/A',
              faculty: 'N/A',
              credit: 0,
              noEnrolled: 0,
            ),
          );

          return DraggableScrollableSheet(
            expand: false,
            builder: (context, scrollController) => SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.orange[100],
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                faculty.fname[0].toUpperCase(),
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange[700],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            faculty.fname,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID: ${faculty.fid}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Faculty Information',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                _buildDetailItem('Name', faculty.fname),
                                _buildDetailItem('ID', faculty.fid.toString()),
                                _buildDetailItem(
                                    'Department', faculty.dept.toString()),
                                _buildDetailItem('Classroom',
                                    'Room ${faculty.classRoom}'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Teaching Course',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  course.cname,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildDetailItem('Course ID', course.cid.toString()),
                                _buildDetailItem('Credits',
                                    '${course.credit} Credits'),
                                _buildDetailItem('Enrolled', course.noEnrolled.toString()),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddFacultyDialog() {
    final fidController = TextEditingController();
    final fnameController = TextEditingController();
    final deptController = TextEditingController();
    final classroomController = TextEditingController();
    int? selectedCourse;
    String? validationError;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Add Faculty"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (validationError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        validationError!,
                        style: TextStyle(
                          color: Colors.red[700],
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                TextField(
                  controller: fidController,
                  decoration: InputDecoration(
                    labelText: "Faculty ID *",
                    hintText: "e.g., 1",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: fnameController,
                  decoration: InputDecoration(
                    labelText: "Faculty Name *",
                    hintText: "e.g., Dr. Smith",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s.]')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deptController,
                  decoration: InputDecoration(
                    labelText: "Department ID *",
                    hintText: "e.g., 101",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: classroomController,
                  decoration: InputDecoration(
                    labelText: "Classroom *",
                    hintText: "e.g., 201",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Course>>(
                  future: _coursesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      return DropdownButtonFormField<int>(
                        value: selectedCourse,
                        decoration: InputDecoration(
                          labelText: "Select Course *",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorText: selectedCourse == null ? "Required" : null,
                        ),
                        hint: const Text("Choose a course"),
                        items: snapshot.data!.map((course) {
                          return DropdownMenuItem(
                            value: course.cid,
                            child: Text(course.cname),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedCourse = value;
                            validationError = null;
                          });
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  validationError = null;
                });

                if (fidController.text.isEmpty) {
                  setState(() {
                    validationError = "Faculty ID is required";
                  });
                  return;
                }

                String? fidError = ValidationUtils.validatePositiveNumber(fidController.text, "Faculty ID");
                if (fidError != null) {
                  setState(() {
                    validationError = fidError;
                  });
                  return;
                }

                if (fnameController.text.isEmpty) {
                  setState(() {
                    validationError = "Faculty Name is required";
                  });
                  return;
                }
                if (ValidationUtils.validateName(fnameController.text) != null) {
                  setState(() {
                    validationError = "Name must contain only letters";
                  });
                  return;
                }
                if (deptController.text.isEmpty) {
                  setState(() {
                    validationError = "Department ID is required";
                  });
                  return;
                }

                String? deptError = ValidationUtils.validatePositiveNumber(deptController.text, "Department ID");
                if (deptError != null) {
                  setState(() {
                    validationError = deptError;
                  });
                  return;
                }

                if (classroomController.text.isEmpty) {
                  setState(() {
                    validationError = "Classroom is required";
                  });
                  return;
                }

                String? classroomError = ValidationUtils.validatePositiveNumber(classroomController.text, "Classroom");
                if (classroomError != null) {
                  setState(() {
                    validationError = classroomError;
                  });
                  return;
                }

                if (selectedCourse == null) {
                  setState(() {
                    validationError = "Course is required";
                  });
                  return;
                }

                try {
                  final faculty = Faculty(
                    fid: int.parse(fidController.text),
                    fname: fnameController.text,
                    course: selectedCourse!,
                    dept: int.parse(deptController.text),
                    classRoom: int.parse(classroomController.text),
                  );
                  await ApiService.addFaculty(faculty);
                  Navigator.pop(context);
                  setState(() {
                    _facultyFuture = ApiService.getFaculty();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Faculty added successfully')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text("Add"),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditFacultyDialog(Faculty faculty) {
    final fnameController = TextEditingController(text: faculty.fname);
    final deptController = TextEditingController(text: faculty.dept.toString());
    final classroomController =
        TextEditingController(text: faculty.classRoom.toString());
    int? selectedCourse = faculty.course;
    String? validationError;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Edit Faculty"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (validationError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        validationError!,
                        style: TextStyle(
                          color: Colors.red[700],
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                TextField(
                  controller: fnameController,
                  decoration: InputDecoration(
                    labelText: "Faculty Name *",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s.]')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deptController,
                  decoration: InputDecoration(
                    labelText: "Department ID *",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: classroomController,
                  decoration: InputDecoration(
                    labelText: "Classroom *",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Course>>(
                  future: _coursesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      return DropdownButtonFormField<int>(
                        value: selectedCourse,
                        decoration: InputDecoration(
                          labelText: "Select Course *",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorText: selectedCourse == null ? "Required" : null,
                        ),
                        items: snapshot.data!.map((course) {
                          return DropdownMenuItem(
                            value: course.cid,
                            child: Text(course.cname),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedCourse = value;
                            validationError = null;
                          });
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  validationError = null;
                });

                if (fnameController.text.isEmpty) {
                  setState(() {
                    validationError = "Faculty Name is required";
                  });
                  return;
                }
                if (ValidationUtils.validateName(fnameController.text) != null) {
                  setState(() {
                    validationError = "Name must contain only letters";
                  });
                  return;
                }
                if (deptController.text.isEmpty) {
                  setState(() {
                    validationError = "Department ID is required";
                  });
                  return;
                }

                String? deptError = ValidationUtils.validatePositiveNumber(deptController.text, "Department ID");
                if (deptError != null) {
                  setState(() {
                    validationError = deptError;
                  });
                  return;
                }

                if (classroomController.text.isEmpty) {
                  setState(() {
                    validationError = "Classroom is required";
                  });
                  return;
                }

                String? classroomError = ValidationUtils.validatePositiveNumber(classroomController.text, "Classroom");
                if (classroomError != null) {
                  setState(() {
                    validationError = classroomError;
                  });
                  return;
                }

                if (selectedCourse == null) {
                  setState(() {
                    validationError = "Course is required";
                  });
                  return;
                }

                try {
                  final updatedFaculty = Faculty(
                    fid: faculty.fid,
                    fname: fnameController.text,
                    course: selectedCourse!,
                    dept: int.parse(deptController.text),
                    classRoom: int.parse(classroomController.text),
                  );
                  await ApiService.updateFaculty(updatedFaculty);
                  Navigator.pop(context);
                  setState(() {
                    _facultyFuture = ApiService.getFaculty();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Faculty updated successfully')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text("Update"),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteFaculty(int fid) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Faculty'),
        content: const Text('Are you sure you want to delete this faculty?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ApiService.deleteFaculty(fid);
                Navigator.pop(context);
                setState(() {
                  _facultyFuture = ApiService.getFaculty();
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Faculty deleted successfully')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== COURSE SCREEN =====================

class CourseScreen extends StatefulWidget {
  const CourseScreen({super.key});

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  late Future<List<Course>> _coursesFuture;

  @override
  void initState() {
    super.initState();
    _coursesFuture = ApiService.getCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Courses",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: FloatingActionButton(
              mini: true,
              onPressed: () => _showAddCourseDialog(),
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Course>>(
        future: _coursesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.book, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'No courses found',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _coursesFuture = ApiService.getCourses();
              });
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.length,
              itemBuilder: (_, index) {
                Course course = snapshot.data![index];
                return _buildCourseCard(course);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildCourseCard(Course course) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showCourseDetails(course),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        course.cname[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.cname,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${course.cid}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text('${course.credit} Cr'),
                    backgroundColor: Colors.green[100],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Faculty: ${course.faculty}',
                      style: const TextStyle(fontSize: 13)),
              Text('Enrolled: ${course.noEnrolled}',
                      style: const TextStyle(fontSize: 13)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: () => _showEditCourseDialog(course),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                    onPressed: () => _confirmDeleteCourse(course.cid),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCourseDetails(Course course) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            course.cname[0].toUpperCase(),
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        course.cname,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ID: ${course.cid}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Course Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildDetailItem('Course Name', course.cname),
                            _buildDetailItem('ID', course.cid.toString()),
                            _buildDetailItem('Faculty', course.faculty),
                            _buildDetailItem('Credits', '${course.credit}'),
                            _buildDetailItem('Enrolled', course.noEnrolled.toString()),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddCourseDialog() {
    final cidController = TextEditingController();
    final cnameController = TextEditingController();
    final facultyController = TextEditingController();
    final creditController = TextEditingController();
    final enrolledController = TextEditingController();
    String? validationError;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Add Course"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (validationError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        validationError!,
                        style: TextStyle(
                          color: Colors.red[700],
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                TextField(
                  controller: cidController,
                  decoration: InputDecoration(
                    labelText: "Course ID *",
                    hintText: "e.g., 101",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: cnameController,
                  decoration: InputDecoration(
                    labelText: "Course Name *",
                    hintText: "e.g., Flutter Basics",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: facultyController,
                  decoration: InputDecoration(
                    labelText: "Faculty *",
                    hintText: "e.g., Dr. Smith",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s.]')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: creditController,
                  decoration: InputDecoration(
                    labelText: "Credits *",
                    hintText: "e.g., 3",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: enrolledController,
                  decoration: InputDecoration(
                    labelText: "No. Enrolled *",
                    hintText: "e.g., 30",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  validationError = null;
                });

                if (cidController.text.isEmpty) {
                  setState(() {
                    validationError = "Course ID is required";
                  });
                  return;
                }

                String? cidError = ValidationUtils.validatePositiveNumber(cidController.text, "Course ID");
                if (cidError != null) {
                  setState(() {
                    validationError = cidError;
                  });
                  return;
                }

                if (cnameController.text.isEmpty) {
                  setState(() {
                    validationError = "Course Name is required";
                  });
                  return;
                }
                if (facultyController.text.isEmpty) {
                  setState(() {
                    validationError = "Faculty is required";
                  });
                  return;
                }
                if (ValidationUtils.validateName(facultyController.text) != null) {
                  setState(() {
                    validationError = "Faculty name must contain only letters";
                  });
                  return;
                }
                if (creditController.text.isEmpty) {
                  setState(() {
                    validationError = "Credits is required";
                  });
                  return;
                }

                String? creditError = ValidationUtils.validatePositiveNumber(creditController.text, "Credits");
                if (creditError != null) {
                  setState(() {
                    validationError = creditError;
                  });
                  return;
                }

                if (enrolledController.text.isEmpty) {
                  setState(() {
                    validationError = "No. Enrolled is required";
                  });
                  return;
                }

                String? enrolledError = ValidationUtils.validatePositiveNumber(enrolledController.text, "No. Enrolled");
                if (enrolledError != null) {
                  setState(() {
                    validationError = enrolledError;
                  });
                  return;
                }

                try {
                  final course = Course(
                    cid: int.parse(cidController.text),
                    cname: cnameController.text,
                    faculty: facultyController.text,
                    credit: int.parse(creditController.text),
                    noEnrolled: int.parse(enrolledController.text),
                  );
                  await ApiService.addCourse(course);
                  Navigator.pop(context);
                  setState(() {
                    _coursesFuture = ApiService.getCourses();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Course added successfully')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text("Add"),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditCourseDialog(Course course) {
    final cnameController = TextEditingController(text: course.cname);
    final facultyController = TextEditingController(text: course.faculty);
    final creditController = TextEditingController(text: course.credit.toString());
    final enrolledController =
        TextEditingController(text: course.noEnrolled.toString());
    String? validationError;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Edit Course"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (validationError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        validationError!,
                        style: TextStyle(
                          color: Colors.red[700],
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                TextField(
                  controller: cnameController,
                  decoration: InputDecoration(
                    labelText: "Course Name *",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: facultyController,
                  decoration: InputDecoration(
                    labelText: "Faculty *",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s.]')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: creditController,
                  decoration: InputDecoration(
                    labelText: "Credits *",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: enrolledController,
                  decoration: InputDecoration(
                    labelText: "No. Enrolled *",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    setState(() {
                      validationError = null;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  validationError = null;
                });

                if (cnameController.text.isEmpty) {
                  setState(() {
                    validationError = "Course Name is required";
                  });
                  return;
                }
                if (facultyController.text.isEmpty) {
                  setState(() {
                    validationError = "Faculty is required";
                  });
                  return;
                }
                if (ValidationUtils.validateName(facultyController.text) != null) {
                  setState(() {
                    validationError = "Faculty name must contain only letters";
                  });
                  return;
                }
                if (creditController.text.isEmpty) {
                  setState(() {
                    validationError = "Credits is required";
                  });
                  return;
                }

                String? creditError = ValidationUtils.validatePositiveNumber(creditController.text, "Credits");
                if (creditError != null) {
                  setState(() {
                    validationError = creditError;
                  });
                  return;
                }

                if (enrolledController.text.isEmpty) {
                  setState(() {
                    validationError = "No. Enrolled is required";
                  });
                  return;
                }

                String? enrolledError = ValidationUtils.validatePositiveNumber(enrolledController.text, "No. Enrolled");
                if (enrolledError != null) {
                  setState(() {
                    validationError = enrolledError;
                  });
                  return;
                }

                try {
                  final updatedCourse = Course(
                    cid: course.cid,
                    cname: cnameController.text,
                    faculty: facultyController.text,
                    credit: int.parse(creditController.text),
                    noEnrolled: int.parse(enrolledController.text),
                  );
                  await ApiService.updateCourse(updatedCourse);
                  Navigator.pop(context);
                  setState(() {
                    _coursesFuture = ApiService.getCourses();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Course updated successfully')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text("Update"),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteCourse(int cid) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Course'),
        content: const Text('Are you sure you want to delete this course?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ApiService.deleteCourse(cid);
                Navigator.pop(context);
                setState(() {
                  _coursesFuture = ApiService.getCourses();
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Course deleted successfully')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
