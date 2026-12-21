# 10. SQLi Prone Parameters_1

### 01

```text
inurl:id= | inurl:pid= | inurl:category= | inurl:cat= | inurl:action= | inurl:sid= | inurl:dir= inurl:& site:example.com
```

### 02

```text
inurl:="view_items.php?id=" OR inurl:="home.php?cat=" OR inurl:="item_book.php?CAT=" OR inurl:="www/index.php?page=" OR inurl:="schule/termine.php?view=" OR inurl:="goods_detail.php?data=" OR inurl:="storemanager/contents/item.php?page_code=" OR inurl:="view_items.php?id=" OR inurl:="customer/board.htm?mode=" OR inurl:="help/com_view.html?code=" OR inurl:="n_replyboard.php?typeboard=" site:example.com
```

### 03

```text
inurl:="eng_board/view.php?T****=" OR inurl:="prev_results.php?prodID=" OR inurl:="bbs/view.php?no=" OR inurl:="gnu/?doc=" OR inurl:="zb/view.php?uid=" OR inurl:="global/product/product.php?gubun=" OR inurl:="m_view.php?ps_db=" OR inurl:="productlist.php?tid=" OR inurl:="product-list.php?id=" OR inurl:="onlinesales/product.php?product_id=" OR inurl:="garden_equipment/Fruit-Cage/product.php?pr=" site:example.com
```

### 04

```text
site:example.com inurl:="product.php?shopprodid=" OR inurl:="product_info.php?products_id=" OR inurl:="productlist.php?tid=" OR inurl:="showsub.php?id=" OR inurl:="productlist.php?fid=" OR inurl:="products.php?cat=" OR inurl:="products.php?cat=" OR inurl:="product-list.php?id=" OR inurl:="product.php?sku=" OR inurl:="store/product.php?productid=" OR inurl:="products.php?cat=" OR inurl:="productList.php?cat="
```

### 05

```text
site:example.com inurl:="product_detail.php?product_id=" OR inurl:="product.php?pid=" OR inurl:="view_items.php?id=" OR inurl:="more_details.php?id=" OR inurl:="county-facts/diary/vcsgen.php?id=" OR inurl:="idlechat/message.php?id=" OR inurl:="podcast/item.php?pid=" OR inurl:="products.php?act=" OR inurl:="details.php?prodId=" OR inurl:="socsci/events/full_details.php?id=" OR inurl:="ourblog.php?categoryid="
```

### 06

```text
site:example.com inurl:="mall/more.php?ProdID=" OR inurl:="archive/get.php?message_id=" OR inurl:="review/review_form.php?item_id=" OR inurl:="english/publicproducts.php?groupid=" OR inurl:="news_and_notices.php?news_id=" OR inurl:="rounds-detail.php?id=" OR inurl:="gig.php?id=" OR inurl:="board/view.php?no=" OR inurl:="index.php?modus=" OR inurl:="news_item.php?id="
```

### 07

```text
site:example.com inurl:="rss.php?cat=" OR inurl:="products/product.php?id=" OR inurl:="details.php?ProdID=" OR inurl:="els_/product/product.php?id=" OR inurl:="store/description.php?iddesc=" OR inurl:="socsci/news_items/full_story.php?id=" OR inurl:="naboard/memo.php?bd=" OR inurl:="bookmark/mybook/bookmark.php?bookPageNo=" OR inurl:="board/board.html?table=" OR inurl:="kboard/kboard.php?board=" OR inurl:="order.asp?lotid=" OR inurl:="goboard/front/board_view.php?code=" OR inurl:="bbs/bbsView.php?id=" OR inurl:="boardView.php?bbs="
```

### 08

```text
site:example.com inurl:="eng/rgboard/view.php?&bbs_id=" OR inurl:="product/product.php?cate=" OR inurl:="content.php?p=" OR inurl:="page.php?module=" OR inurl:="?pid=" OR inurl:="bookpage.php?id=" OR inurl:="cbmer/congres/page.php?LAN=" OR inurl:="content.php?id=" OR inurl:="news.php?ID=" OR inurl:="photogallery.php?id=" OR inurl:="index.php?id=" OR inurl:="product/product.php?product_no=" OR inurl:="nyheder.htm?show=" OR inurl:="book.php?ID=" OR inurl:="print.php?id=" OR inurl:="detail.php?id=" OR inurl:="book.php?id=" OR inurl:="content.php?PID="
```

### 09

```text
site:example.com inurl:="more_detail.php?id=" OR inurl:="content.php?id=" OR inurl:="view_items.php?id=" OR inurl:="view_author.php?id=" OR inurl:="main.php?id=" OR inurl:="english/fonction/print.php?id=" OR inurl:="magazines/adult_magazine_single_page.php?magid=" OR inurl:="product_details.php?prodid=" OR inurl:="magazines/adult_magazine_full_year.php?magid=" OR inurl:="products/card.php?prodID=" OR inurl:="catalog/product.php?cat_id=" OR inurl:="e_board/modifyform.html?code=" OR inurl:="community/calendar-event-fr.php?id="
```

### 10

```text
site:example.com inurl:="products.php?p=" OR inurl:="news.php?id=" OR inurl:="StoreRedirect.php?ID=" OR inurl:="subcategories.php?id=" OR inurl:="tek9.php?" OR inurl:="template.php?Action=Item&pid=" OR inurl:="topic.php?ID=" OR inurl:="tuangou.php?bookid=" OR inurl:="type.php?iType=" OR inurl:="updatebasket.php?bookid=" OR inurl:="updates.php?ID=" OR inurl:="view.php?cid=" OR inurl:="view_cart.php?title=" OR inurl:="view_detail.php?ID=" OR inurl:="viewcart.php?CartId=" OR inurl:="viewCart.php?userID=" OR inurl:="viewCat_h.php?idCategory=" OR inurl:="viewevent.php?EventID="
```

### 11

```text
site:example.com inurl:="viewitem.php?recor=" OR inurl:="viewPrd.php?idcategory=" OR inurl:="ViewProduct.php?misc=" OR inurl:="voteList.php?item_ID=" OR inurl:="whatsnew.php?idCategory=" OR inurl:="WsAncillary.php?ID=" OR inurl:="WsPages.php?ID=noticiasDetalle.php?xid=" OR inurl:="sitio/item.php?idcd=" OR inurl:="index.php?site=" OR inurl:="de/content.php?page_id=" OR inurl:="gallerysort.php?iid=" OR inurl:="docDetail.aspx?chnum=" OR inurl:="index.php?section=" OR inurl:="index.php?page=" OR inurl:="index.php?page=" OR inurl:="en/publications.php?id=" OR inurl:="events/detail.php?ID=" OR inurl:="forum/profile.php?id=" OR inurl:="media/pr.php?id=" OR inurl:="content.php?ID=" OR inurl:="cloudbank/detail.php?ID=" OR inurl:="pages.php?id=" OR inurl:="news.php?id=" OR inurl:="beitrag_D.php?id=" OR inurl:="content/index.php?id=" OR inurl:="index.php?i="
```

### 12

```text
site:example.com inurl:="?action=" OR inurl:="index.php?page=" OR inurl:="beitrag_F.php?id=" OR inurl:="index.php?pageid=" OR inurl:="page.php?modul=" OR inurl:="detail.php?id=" OR inurl:="index.php?w=" OR inurl:="index.php?modus=" OR inurl:="news.php?id=" OR inurl:="news.php?id=" OR inurl:="aktuelles/meldungen-detail.php?id=" OR inurl:="item.php?id=" OR inurl:="obio/detail.php?id=" OR inurl:="page/de/produkte/produkte.php?prodID=" OR inurl:="packages_display.php?ref=" OR inurl:="shop/index.php?cPath=" OR inurl:="modules.php?bookid=" OR inurl:="view/7/9628/1.html?reply=" OR inurl:="product_details.php?prodid=" OR inurl:="catalog/product.php?pid=" OR inurl:="rating.php?id=" OR inurl:="?page="
```

### 13

```text
site:example.com inurl:="catalog/main.php?cat_id=" OR inurl:="index.php?page=" OR inurl:="detail.php?prodid=" OR inurl:="products/product.php?pid=" OR inurl:="news.php?id=" OR inurl:="book_detail.php?BookID=" OR inurl:="catalog/main.php?cat_id=" OR inurl:="catalog/main.php?cat_id=" OR inurl:="default.php?cPath=" OR inurl:="catalog/main.php?cat_id=" OR inurl:="catalog/main.php?cat_id=" OR inurl:="category.php?catid=" OR inurl:="categories.php?cat=" OR inurl:="categories.php?cat=" OR inurl:="detail.php?prodID=" OR inurl:="detail.php?id=" OR inurl:="category.php?id=" OR inurl:="hm/inside.php?id=" OR inurl:="index.php?area_id=" OR inurl:="" OR inurl:="gallery.php?id=" OR inurl:="products.php?cat="
```

### 14

```text
site:example.com inurl:="products.php?cat=" OR inurl:="media/pr.php?id=" OR inurl:="books/book.php?proj_nr=" OR inurl:="products/card.php?prodID=" OR inurl:="general.php?id=" OR inurl:="news.php?t=" OR inurl:="usb/devices/showdev.php?id=" OR inurl:="content/detail.php?id=" OR inurl:="templet.php?acticle_id=" OR inurl:="news/news/title_show.php?id=" OR inurl:="product.php?id=" OR inurl:="index.php?url=" OR inurl:="cryolab/content.php?cid=" OR inurl:="ls.php?id=" OR inurl:="s.php?w=" OR inurl:="abroad/page.php?cid=" OR inurl:="bayer/dtnews.php?id=" OR inurl:="news/temp.php?id=" OR inurl:="index.php?url=" OR inurl:="book/bookcover.php?bookid=" OR inurl:="index.php/en/component/pvm/?view=" OR inurl:="product/list.php?pid="
```

### 15

```text
site:example.com inurl:="cats.php?cat=" OR inurl:="software_categories.php?cat_id=" OR inurl:="print.php?sid=" OR inurl:="about.php?cartID=" OR inurl:="accinfo.php?cartId=" OR inurl:="acclogin.php?cartID=" OR inurl:="add.php?bookid=" OR inurl:="add_cart.php?num=" OR inurl:="addcart.php?" OR inurl:="addItem.php" OR inurl:="add-to-cart.php?ID=" OR inurl:="addToCart.php?idProduct=" OR inurl:="addtomylist.php?ProdId=" OR inurl:="adminEditProductFields.php?intProdID=" OR inurl:="advSearch_h.php?idCategory=" OR inurl:="affiliate.php?ID=" OR inurl:="affiliate-agreement.cfm?storeid=" OR inurl:="affiliates.php?id=" OR inurl:="ancillary.php?ID=" OR inurl:="archive.php?id=" OR inurl:="article.php?id=" OR inurl:="phpx?PageID" OR inurl:="basket.php?id=" OR inurl:="Book.php?bookID=" OR inurl:="book_list.php?bookid=" OR inurl:="book_view.php?bookid=" OR inurl:="BookDetails.php?ID=" OR inurl:="browse.php?catid=" OR inurl:="browse_item_details.php" OR inurl:="Browse_Item_Details.php?Store_Id=" OR inurl:="buy.php?" OR inurl:="buy.php?bookid=" OR inurl:="bycategory.php?id=" OR inurl:="cardinfo.php?card=" OR inurl:="cart.php?action=" OR inurl:="cart.php?cart_id="
```

