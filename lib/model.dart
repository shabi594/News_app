class Newsquerymodel {
  late String newshead;
  late String newsdep;
  late String newsimg;
  late String newsUrl;

  Newsquerymodel({
    this.newshead = "No headline available",
    this.newsdep = "No description available",
    this.newsimg = "",
    this.newsUrl = "",
  });
  factory Newsquerymodel.fromMap(Map news) {
    return Newsquerymodel(
      newshead: news["title"] ?? "No headline available",
      newsdep: news["description"] ?? "No description available",
      newsimg: news["urlToImage"] ?? "",
      newsUrl: news["url"] ?? "",
    );
  }
}