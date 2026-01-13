class Newsquerymodel
{
  late String newshead;
  late String newsdep;
  late String newsimg;
  late String newsUrl;
  Newsquerymodel({ this.newshead = "NEWS HEADLINE" ,  this.newsdep = "SOME NEWS" ,  this.newsimg = "SOME URL" , this.newsUrl = "SOME URL"});

  factory Newsquerymodel.fromMap(Map news)
  {
    return Newsquerymodel(
        newshead: news["title"],
        newsdep: news["description"],
        newsimg: news["urlToImage"],
        newsUrl: news["url"]
    );
  }
}

