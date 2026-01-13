import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:my_app/model.dart';
import 'package:http/http.dart';
import 'package:my_app/catagory.dart' as myCategory;
import 'webview.dart';



class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  TextEditingController searchController = new TextEditingController();
  List<Newsquerymodel> Newsmodellist = <Newsquerymodel>[];
  List<Newsquerymodel> Newsmodellistcoursal = <Newsquerymodel>[];
  List<String> navbaritems = [
    "Top News",
    "Pakistan",
    "World",
    "Finance",
    "Health"
  ];

  bool isLoading = true;
  final List<Color> items = [Colors.black, Colors.pink, Colors.red];

  Future<void> getNewsbyquery(String query) async {
    try {
      final String url =
          "https://newsapi.org/v2/everything?q=$query&from=2025-06-08&sortBy=publishedAt&apiKey=c1d273a5d59841cf8443bef68d35c075";

      Response response = await get(Uri.parse(url));
      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);

        setState(() {
          if (data["articles"] != null) {
            Newsmodellist = [];  // Clear previous list to avoid duplicates
            data["articles"].forEach((element) {
              try {
                Newsquerymodel newsquerymodel = Newsquerymodel.fromMap(element);
                Newsmodellist.add(newsquerymodel);
              } catch (e) {
                print("Error parsing news article: $e");
              }
            });
          } else {
            print("No articles found");
          }
        });
      } else {
        print("Failed to fetch news ${response.statusCode}");
      }
    } catch (e) {
      print("Error occurred: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> getNewsbypakistan(String query) async {
    try {
      final String url =
          "https://newsapi.org/v2/everything?q=$query&from=2025-06-08&sortBy=publishedAt&apiKey=c1d273a5d59841cf8443bef68d35c075";

      Response response = await get(Uri.parse(url));
      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);

        setState(() {
          if (data["articles"] != null) {
            Newsmodellistcoursal = [];  // Clear previous list to avoid duplicates
            data["articles"].forEach((element) {
              try {
                Newsquerymodel newsquerymodel = Newsquerymodel.fromMap(element);
                Newsmodellistcoursal.add(newsquerymodel);
              } catch (e) {
                print("Error parsing news article: $e");
              }
            });
          } else {
            print("No articles found");
          }
        });
      } else {
        print("Failed to fetch news ${response.statusCode}");
      }
    } catch (e) {
      print("Error occurred: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getNewsbyquery("World");
    getNewsbypakistan("Pakistan");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: "News",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(
                text: " app",
                style: TextStyle(
                  color: Colors.yellow,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Container(
          color: Colors.black,
          child: Column(
            children: [
              // Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.black, width: 2),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if((searchController.text).replaceAll("","") == " "){
                          print("Blank search");
                        }else{
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => myCategory.Category(query: searchController.text),
                            ),
                          );
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(0, 0, 7, 0),
                        child: const Icon(
                          Icons.search,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (value){
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => myCategory.Category(query: value),
                            ),
                          );
                        },
                        decoration:  InputDecoration(
                          hintText: "Search the news",
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Horizontal, Scrollable Navbar
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: navbaritems.length,
                  itemBuilder: (context, index) {
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    myCategory.Category(query: navbaritems[index])));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Center(
                          child: Text(
                            navbaritems[index],
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Carousel Slider
              CarouselSlider(
                options: CarouselOptions(
                  height: 200,
                  autoPlay: true,
                  enlargeCenterPage: true,
                ),
                items: Newsmodellistcoursal.map((instance) {
                  return Builder(
                    builder: (BuildContext context) {
                      return InkWell(
                        onTap: () {
                          print("Opening URL: ${instance.newsUrl}"); // Debugging URL
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Webview(initialUrl: instance.newsUrl),
                            ),
                          );
                        },


                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 15),
                          child: Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    instance.newsimg,//Display image
                                    fit: BoxFit.cover,
                                    height: 200,
                                    width: double.infinity,
                                  ),
                                ),
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.black12.withOpacity(0),
                                          Colors.black,
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                                      child: Text(
                                        instance.newshead,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),

              Container(
                margin: const EdgeInsets.fromLTRB(15, 25, 0, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: const [
                    Text(
                      "LATEST NEWS",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 29,color: Colors.white),
                    ),
                  ],
                ),
              ),
              // News List
              ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: Newsmodellist.length,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      print("Opening URL: ${Newsmodellist[index].newsUrl}"); // Debugging URL
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Webview(initialUrl: Newsmodellist[index].newsUrl),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 1.0,
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Image.network(
                                Newsmodellist[index].newsimg,
                                fit: BoxFit.cover,
                                height: 200,
                                width: double.infinity,
                                errorBuilder: (context, error, stackTrace) {
                                  return Image.asset(
                                    'assets/placeholder.jpg',
                                    fit: BoxFit.cover,
                                    height: 200,
                                    width: double.infinity,
                                  );
                                },
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.black12.withOpacity(0),
                                      Colors.black,
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                                padding: const EdgeInsets.fromLTRB(15, 15, 10, 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      Newsmodellist[index].newshead,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      Newsmodellist[index].newsdep.length > 50 ? "${Newsmodellist[index].newsdep.substring(0,55)}...." : Newsmodellist[index].newsdep , style: TextStyle(color: Colors.white , fontSize: 12)
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}









