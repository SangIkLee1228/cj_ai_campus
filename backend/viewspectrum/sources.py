"""수집 대상 RSS 피드 목록.

lean 은 언론사 단위의 대략적 성향 태그(v1)로, 이후 기사 단위 성향 분류
모델로 교체할 수 있다. URL 이 죽어 있으면 수집 단계에서 건너뛰므로
목록에 남아 있어도 무방하다.
"""

FEEDS = [
    # --- 보수 성향 ---
    {"outlet": "조선일보", "lean": "conservative", "category": "정치",
     "url": "https://www.chosun.com/arc/outboundfeeds/rss/category/politics/?outputType=xml"},
    {"outlet": "조선일보", "lean": "conservative", "category": "경제",
     "url": "https://www.chosun.com/arc/outboundfeeds/rss/category/economy/?outputType=xml"},
    {"outlet": "동아일보", "lean": "conservative", "category": "정치",
     "url": "https://rss.donga.com/politics.xml"},
    {"outlet": "동아일보", "lean": "conservative", "category": "경제",
     "url": "https://rss.donga.com/economy.xml"},

    # --- 진보 성향 ---
    {"outlet": "한겨레", "lean": "progressive", "category": "정치",
     "url": "https://www.hani.co.kr/rss/politics/"},
    {"outlet": "한겨레", "lean": "progressive", "category": "경제",
     "url": "https://www.hani.co.kr/rss/economy/"},
    {"outlet": "경향신문", "lean": "progressive", "category": "정치",
     "url": "https://www.khan.co.kr/rss/rssdata/politic_news.xml"},
    {"outlet": "경향신문", "lean": "progressive", "category": "경제",
     "url": "https://www.khan.co.kr/rss/rssdata/economy_news.xml"},

    # --- 중도 성향 ---
    {"outlet": "한국경제", "lean": "moderate", "category": "경제",
     "url": "https://www.hankyung.com/feed/economy"},
    {"outlet": "SBS", "lean": "moderate", "category": "정치",
     "url": "https://news.sbs.co.kr/news/SectionRssFeed.do?sectionId=01"},
    {"outlet": "SBS", "lean": "moderate", "category": "사회",
     "url": "https://news.sbs.co.kr/news/SectionRssFeed.do?sectionId=03"},
    {"outlet": "매일경제", "lean": "moderate", "category": "경제",
     "url": "https://www.mk.co.kr/rss/30100041/"},

    # --- 섹션 확장: 사회 / 국제 / 생활·문화 / IT / 스포츠 ---
    {"outlet": "조선일보", "lean": "conservative", "category": "사회",
     "url": "https://www.chosun.com/arc/outboundfeeds/rss/category/national/?outputType=xml"},
    {"outlet": "조선일보", "lean": "conservative", "category": "국제",
     "url": "https://www.chosun.com/arc/outboundfeeds/rss/category/international/?outputType=xml"},
    {"outlet": "조선일보", "lean": "conservative", "category": "스포츠",
     "url": "https://www.chosun.com/arc/outboundfeeds/rss/category/sports/?outputType=xml"},
    {"outlet": "동아일보", "lean": "conservative", "category": "사회",
     "url": "https://rss.donga.com/national.xml"},
    {"outlet": "동아일보", "lean": "conservative", "category": "국제",
     "url": "https://rss.donga.com/international.xml"},
    {"outlet": "동아일보", "lean": "conservative", "category": "스포츠",
     "url": "https://rss.donga.com/sports.xml"},
    {"outlet": "동아일보", "lean": "conservative", "category": "생활/문화",
     "url": "https://rss.donga.com/culture.xml"},
    {"outlet": "한겨레", "lean": "progressive", "category": "사회",
     "url": "https://www.hani.co.kr/rss/society/"},
    {"outlet": "한겨레", "lean": "progressive", "category": "국제",
     "url": "https://www.hani.co.kr/rss/international/"},
    {"outlet": "한겨레", "lean": "progressive", "category": "생활/문화",
     "url": "https://www.hani.co.kr/rss/culture/"},
    {"outlet": "한겨레", "lean": "progressive", "category": "스포츠",
     "url": "https://www.hani.co.kr/rss/sports/"},
    {"outlet": "한겨레", "lean": "progressive", "category": "IT",
     "url": "https://www.hani.co.kr/rss/science/"},
    {"outlet": "경향신문", "lean": "progressive", "category": "사회",
     "url": "https://www.khan.co.kr/rss/rssdata/society_news.xml"},
    {"outlet": "경향신문", "lean": "progressive", "category": "국제",
     "url": "https://www.khan.co.kr/rss/rssdata/kh_world.xml"},
    {"outlet": "경향신문", "lean": "progressive", "category": "스포츠",
     "url": "https://www.khan.co.kr/rss/rssdata/kh_sports.xml"},
    {"outlet": "경향신문", "lean": "progressive", "category": "생활/문화",
     "url": "https://www.khan.co.kr/rss/rssdata/culture_news.xml"},
    {"outlet": "경향신문", "lean": "progressive", "category": "IT",
     "url": "https://www.khan.co.kr/rss/rssdata/it_news.xml"},
]
