/*
 * TextSwap Java User Interface (minimal: queries only)
 * ====================================================
 *
 * Database Management Systems
 * Department of Computer Science & Engineering
 * University of California - Riverside
 *
 * Target DBMS: 'Postgres'
 *
 */


import java.sql.DriverManager;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.math.BigDecimal;
import java.io.BufferedReader;
import java.io.InputStreamReader;

public class TextSwap {

   // reference to physical database connection.
   private Connection _connection = null;

   // handling the keyboard inputs through a BufferedReader
   static BufferedReader in = new BufferedReader(
                                new InputStreamReader(System.in));

   public TextSwap (String dbname, String dbport, String user, String passwd) throws SQLException {

      System.out.print("Connecting to database...");
      try{
         // constructs the connection URL
         String url = "jdbc:postgresql://localhost:" + dbport + "/" + dbname;
         System.out.println ("Connection URL: " + url + "\n");

         // obtain a physical connection
         this._connection = DriverManager.getConnection(url, user, passwd);
         System.out.println("Done");
      }catch (Exception e){
         System.err.println("Error - Unable to Connect to Database: " + e.getMessage() );
         System.out.println("Make sure you started postgres on this machine");
         System.exit(-1);
      }//end catch
   }//end TextSwap

   /**
    * Executes an INSERT/UPDATE/DELETE. Each "?" is filled, in order, from params.
    * Returns the number of rows affected.
    */
   public int executeUpdate (String sql, Object... params) throws SQLException {
      PreparedStatement stmt = this._connection.prepareStatement (sql);
      for (int i = 0; i < params.length; i++) {
         stmt.setObject (i + 1, params[i]);
      }//end for
      int n = stmt.executeUpdate ();
      stmt.close ();
      return n;
   }//end executeUpdate

   /**
    * Executes a SELECT and prints the rows to standard out. Each "?" is
    * filled, in order, from params. Returns the number of rows returned.
    */
   public int executeQuery (String query, Object... params) throws SQLException {
      PreparedStatement stmt = this._connection.prepareStatement (query);
      for (int i = 0; i < params.length; i++) {
         stmt.setObject (i + 1, params[i]);
      }//end for
      ResultSet rs = stmt.executeQuery ();

      ResultSetMetaData rsmd = rs.getMetaData ();
      int numCol = rsmd.getColumnCount ();
      int rowCount = 0;

      // iterates through the result set and output them to standard out.
      boolean outputHeader = true;
      while (rs.next()){
         if(outputHeader){
            for(int i = 1; i <= numCol; i++){
               System.out.print(rsmd.getColumnLabel(i) + "\t");
            }
            System.out.println();
            outputHeader = false;
         }
         for (int i=1; i<=numCol; ++i)
            System.out.print (rs.getString (i) + "\t");
         System.out.println ();
         ++rowCount;
      }//end while
      stmt.close ();
      return rowCount;
   }//end executeQuery

   /**
    * Q7: buys a listing as ONE transaction (insert purchase + mark listing sold).
    * Returns 1 if the purchase went through, 0 if it was rejected (rolled back).
    */
   public int buyListing (int lid, int buyer) throws SQLException {
      this._connection.setAutoCommit (false);
      try {
         int n = executeUpdate (
            "INSERT INTO Purchase (pid, lid, buyer_id, price, sale_date) " +
            "SELECT (SELECT COALESCE(MAX(pid), 0) + 1 FROM Purchase), l.lid, ?, l.price, CURRENT_DATE " +
            "FROM Listing l " +
            "WHERE l.lid = ? AND l.status = 'active' AND l.seller_id <> ?",
            buyer, lid, buyer);
         if (n == 1) {
            n = executeUpdate ("UPDATE Listing SET status = 'sold' WHERE lid = ? AND status = 'active'", lid);
         }//end if
         if (n == 1) {
            this._connection.commit ();
            return 1;
         }//end if
         this._connection.rollback ();
         return 0;
      } catch (SQLException e) {
         this._connection.rollback ();
         throw e;
      } finally {
         this._connection.setAutoCommit (true);
      }//end try
   }//end buyListing

   /**
    * Returns the seller's student id for a listing, or -1 if there is no such listing.
    */
   public int sellerOf (int lid) throws SQLException {
      PreparedStatement stmt = this._connection.prepareStatement (
         "SELECT seller_id FROM Listing WHERE lid = ?");
      stmt.setInt (1, lid);
      ResultSet rs = stmt.executeQuery ();
      int seller = rs.next () ? rs.getInt (1) : -1;
      stmt.close ();
      return seller;
   }//end sellerOf

   /**
    * Returns the next unused integer id for a table (MAX + 1).
    * Table and column names are program constants, never user input.
    */
   public int nextId (String table, String column) throws SQLException {
      Statement stmt = this._connection.createStatement ();
      ResultSet rs = stmt.executeQuery ("SELECT COALESCE(MAX(" + column + "), 0) + 1 FROM " + table);
      rs.next ();
      int id = rs.getInt (1);
      stmt.close ();
      return id;
   }//end nextId

   /**
    * Method to close the physical connection if it is open.
    */
   public void cleanup(){
      try{
         if (this._connection != null){
            this._connection.close ();
         }//end if
      }catch (SQLException e){
         // ignored.
      }//end try
   }//end cleanup

   public static void main (String[] args) {
      if (args.length != 3) {
         System.err.println (
            "Usage: " +
            "java [-classpath <classpath>] " +
            TextSwap.class.getName () +
            " <dbname> <port> <user>");
         return;
      }//end if

      Greeting();
      TextSwap esql = null;
      try{
         // use postgres JDBC driver.
         Class.forName ("org.postgresql.Driver").newInstance ();
         String dbname = args[0];
         String dbport = args[1];
         String user = args[2];
         esql = new TextSwap (dbname, dbport, user, "");

         boolean keepon = true;
         while(keepon) {
            System.out.println("MAIN MENU");
            System.out.println("---------");
            System.out.println("a. Search active listings by title, author, or ISBN");
            System.out.println("b. Wishlist summary for a student (cheapest price, seller rating)");
            System.out.println("c. Unmet demand: wishlisted books with no active listings");
            System.out.println("d. Sales statistics by book title");
            System.out.println("e. Top sellers (minimum rating and number of sales)");
            System.out.println("f. Demand versus supply for every book");
            System.out.println("g. Buy a listing");
            System.out.println("h. Message thread between two students about a listing");
            System.out.println("i. Change a listing's price or cancel it");
            System.out.println("j. Register a student");
            System.out.println("k. Post a listing");
            System.out.println("l. Delete a student");
            System.out.println("m. Remove a book from a wishlist");
            System.out.println("n. Search students by name or email");
            System.out.println("o. Add a book to a wishlist");
            System.out.println("p. Leave a review for a purchase");
            System.out.println("q. Send a message about a listing");
            System.out.println("x. < EXIT");

            switch (readChoice()){
               case 'a': Query1(esql); break;
               case 'b': Query2(esql); break;
               case 'c': Query3(esql); break;
               case 'd': Query4(esql); break;
               case 'e': Query5(esql); break;
               case 'f': Query6(esql); break;
               case 'g': Query7(esql); break;
               case 'h': Query8(esql); break;
               case 'i': Query9(esql); break;
               case 'j': Query10(esql); break;
               case 'k': Query11(esql); break;
               case 'l': Query12(esql); break;
               case 'm': Query13(esql); break;
               case 'n': Query14(esql); break;
               case 'o': Query15(esql); break;
               case 'p': Query16(esql); break;
               case 'q': Query17(esql); break;
               case 'x': keepon = false; break;
               default : System.out.println("Unrecognized choice!"); break;
            }//end switch
         }//end while
      }catch(Exception e) {
         System.err.println (e.getMessage ());
      }finally{
         try{
            if(esql != null) {
               System.out.print("Disconnecting from database...");
               esql.cleanup ();
               System.out.println("Done\n\nBye !");
            }//end if
         }catch (Exception e) {
            // ignored.
         }//end try
      }//end try
   }//end main

   public static void Greeting(){
      System.out.println(
         "\n\n*******************************************************\n" +
         "              TextSwap User Interface      	               \n" +
         "*******************************************************\n");
   }//end Greeting

   /*
    * Reads the users choice (a single letter) given from the keyboard
    * @char
    **/
   public static char readChoice() {
      // returns only if a correct value is given.
      do {
         System.out.print("Please make your choice: ");
         try { // read one line; accept a single letter
            String line = in.readLine();
            if (line == null) { return 'q'; } // end of input: exit
            line = line.trim().toLowerCase();
            if (line.length() == 1) { return line.charAt(0); }
         }catch (Exception e) {
            // fall through to the message below
         }//end try
         System.out.println("Your input is invalid!");
      }while (true);
   }//end readChoice

   // Q1: search active listings (multi-table join)
   public static void Query1(TextSwap esql){
      try{
         System.out.print("\tSearch text (title, author, or ISBN): ");
         String term = in.readLine().trim();
         System.out.print("\tMaximum price: $");
         BigDecimal maxPrice = new BigDecimal(in.readLine().trim());
         System.out.print("\tCondition good/fair/poor (blank = any): ");
         String cond = in.readLine().trim().toLowerCase();
         if (cond.isEmpty()) cond = null;

         String query = "SELECT l.lid, b.title, b.edition, b.isbn, l.price, l.condition, " +
                        "       s.name AS seller, sr.avg_rating AS seller_rating, " +
                        "       COALESCE(sr.num_reviews, 0) AS seller_reviews " +
                        "FROM Listing l " +
                        "JOIN Book b ON b.isbn = l.isbn " +
                        "JOIN Student s ON s.sid = l.seller_id " +
                        "LEFT JOIN (SELECT l2.seller_id, ROUND(AVG(r.rating), 2) AS avg_rating, COUNT(r.rid) AS num_reviews " +
                        "           FROM Listing l2 " +
                        "           JOIN Purchase p ON p.lid = l2.lid " +
                        "           JOIN Review r ON r.pid = p.pid " +
                        "           GROUP BY l2.seller_id) sr ON sr.seller_id = l.seller_id " +
                        "WHERE l.status = 'active' " +
                        "  AND (b.title ILIKE ? OR b.authors ILIKE ? OR b.isbn = ?) " +
                        "  AND l.price <= ? " +
                        "  AND (CAST(? AS text) IS NULL OR l.condition = CAST(? AS text)) " +
                        "ORDER BY l.price ASC, sr.avg_rating DESC NULLS LAST";

         int rowCount = esql.executeQuery(query, "%" + term + "%", "%" + term + "%", term, maxPrice, cond, cond);
         System.out.println("total row(s): " + rowCount);
      }catch(Exception e){
         printError(e);
      }
   }//end Query1

   // Q2: wishlist summary for one student
   public static void Query2(TextSwap esql){
      try{
         System.out.print("\tStudent id: ");
         int sid = Integer.parseInt(in.readLine().trim());

         String query = "SELECT b.isbn, b.title, MIN(l.price) AS cheapest_price, " +
                        "       COUNT(l.lid) AS active_copies, " +
                        "       ROUND(AVG(sr.avg_rating), 2) AS avg_seller_rating " +
                        "FROM Wishlist w " +
                        "JOIN Book b ON b.isbn = w.isbn " +
                        "JOIN Listing l ON l.isbn = b.isbn AND l.status = 'active' " +
                        "LEFT JOIN (SELECT l2.seller_id, AVG(r.rating) AS avg_rating " +
                        "           FROM Listing l2 " +
                        "           JOIN Purchase p ON p.lid = l2.lid " +
                        "           JOIN Review r ON r.pid = p.pid " +
                        "           GROUP BY l2.seller_id) sr ON sr.seller_id = l.seller_id " +
                        "WHERE w.sid = ? " +
                        "GROUP BY b.isbn, b.title " +
                        "ORDER BY cheapest_price ASC";

         int rowCount = esql.executeQuery(query, sid);
         System.out.println("total row(s): " + rowCount);
      }catch(Exception e){
         printError(e);
      }
   }//end Query2

   // Q3: unmet demand (NOT EXISTS)
   public static void Query3(TextSwap esql){
      try{
         String query = "SELECT b.isbn, b.title, COUNT(*) AS wishlist_entries " +
                        "FROM Wishlist w " +
                        "JOIN Book b ON b.isbn = w.isbn " +
                        "WHERE NOT EXISTS (SELECT 1 FROM Listing l " +
                        "                  WHERE l.isbn = b.isbn AND l.status = 'active') " +
                        "GROUP BY b.isbn, b.title " +
                        "ORDER BY wishlist_entries DESC, b.title";

         int rowCount = esql.executeQuery(query);
         System.out.println("total row(s): " + rowCount);
      }catch(Exception e){
         printError(e);
      }
   }//end Query3

   // Q4: sales statistics by title (aggregate)
   public static void Query4(TextSwap esql){
      try{
         String query = "SELECT b.title, COUNT(*) AS total_sales, ROUND(AVG(p.price), 2) AS avg_sale_price, " +
                        "       MIN(p.price) AS lowest_sale, MAX(p.price) AS highest_sale " +
                        "FROM Purchase p " +
                        "JOIN Listing l ON l.lid = p.lid " +
                        "JOIN Book b ON b.isbn = l.isbn " +
                        "GROUP BY b.isbn, b.title " +
                        "ORDER BY total_sales DESC, avg_sale_price DESC, b.title";

         int rowCount = esql.executeQuery(query);
         System.out.println("total row(s): " + rowCount);
      }catch(Exception e){
         printError(e);
      }
   }//end Query4

   // Q5: top sellers (HAVING + ranking)
   public static void Query5(TextSwap esql){
      try{
         System.out.print("\tMinimum average rating (e.g. 4.5): ");
         BigDecimal minRating = new BigDecimal(in.readLine().trim());
         System.out.print("\tMinimum completed sales (e.g. 5): ");
         int minSales = Integer.parseInt(in.readLine().trim());

         String query = "SELECT s.sid, s.name, COUNT(DISTINCT p.pid) AS completed_sales, " +
                        "       COUNT(r.rid) AS reviews, ROUND(AVG(r.rating), 2) AS avg_rating, " +
                        "       MAX(r.rating) AS best_review " +
                        "FROM Student s " +
                        "JOIN Listing l ON l.seller_id = s.sid " +
                        "JOIN Purchase p ON p.lid = l.lid " +
                        "LEFT JOIN Review r ON r.pid = p.pid " +
                        "GROUP BY s.sid, s.name " +
                        "HAVING AVG(r.rating) > ? AND COUNT(DISTINCT p.pid) >= ? " +
                        "ORDER BY avg_rating DESC, completed_sales DESC";

         int rowCount = esql.executeQuery(query, minRating, minSales);
         System.out.println("total row(s): " + rowCount);
      }catch(Exception e){
         printError(e);
      }
   }//end Query5

   // Q6: demand versus supply
   public static void Query6(TextSwap esql){
      try{
         String query = "SELECT b.isbn, b.title, " +
                        "       COALESCE(w.cnt, 0) AS wishlist_entries, " +
                        "       COALESCE(a.cnt, 0) AS active_listings, " +
                        "       CASE WHEN COALESCE(a.cnt, 0) = 0 THEN NULL " +
                        "            ELSE ROUND(COALESCE(w.cnt, 0)::numeric / a.cnt, 2) END AS demand_per_listing " +
                        "FROM Book b " +
                        "LEFT JOIN (SELECT isbn, COUNT(*) AS cnt FROM Wishlist GROUP BY isbn) w ON w.isbn = b.isbn " +
                        "LEFT JOIN (SELECT isbn, COUNT(*) AS cnt FROM Listing WHERE status = 'active' GROUP BY isbn) a ON a.isbn = b.isbn " +
                        "ORDER BY demand_per_listing DESC NULLS FIRST, wishlist_entries DESC, b.title";

         int rowCount = esql.executeQuery(query);
         System.out.println("total row(s): " + rowCount);
      }catch(Exception e){
         printError(e);
      }
   }//end Query6

   // Q7: buy a listing (transaction)
   public static void Query7(TextSwap esql){
      try{
         System.out.print("\tListing id to buy: ");
         int lid = Integer.parseInt(in.readLine().trim());
         System.out.print("\tYour student id (buyer): ");
         int buyer = Integer.parseInt(in.readLine().trim());

         int n = esql.buyListing(lid, buyer);
         System.out.println(n == 1 ? "Purchase recorded and listing marked sold."
                                   : "Purchase rejected (listing missing, not active, or you are the seller). Nothing changed.");
      }catch(Exception e){
         printError(e);
      }
   }//end Query7

   // Q8: message thread
   public static void Query8(TextSwap esql){
      try{
         System.out.print("\tListing id: ");
         int lid = Integer.parseInt(in.readLine().trim());
         System.out.print("\tFirst student id: ");
         int a = Integer.parseInt(in.readLine().trim());
         System.out.print("\tSecond student id: ");
         int b = Integer.parseInt(in.readLine().trim());

         // one of the two students must be the seller of the listing
         int seller = esql.sellerOf(lid);
         if (seller == -1) {
            System.out.println("No listing with id " + lid + ".");
            return;
         }//end if
         if (seller != a && seller != b) {
            System.out.println("One of the two students must be the seller of listing " + lid + ".");
            return;
         }//end if

         String query = "SELECT m.mid, m.sent_date, s.name AS sender, m.body " +
                        "FROM Message m " +
                        "JOIN Student s ON s.sid = m.sender_id " +
                        "WHERE m.lid = ? " +
                        "  AND ((m.sender_id = ? AND m.receiver_id = ?) " +
                        "    OR (m.sender_id = ? AND m.receiver_id = ?)) " +
                        "ORDER BY m.sent_date ASC";

         int rowCount = esql.executeQuery(query, lid, a, b, b, a);
         System.out.println("total row(s): " + rowCount);
      }catch(Exception e){
         printError(e);
      }
   }//end Query8

   // Q9: reprice or cancel a listing (only the seller, only while active)
   public static void Query9(TextSwap esql){
      try{
         System.out.print("\t1 = change price, 2 = cancel listing: ");
         int choice = Integer.parseInt(in.readLine().trim());
         System.out.print("\tListing id: ");
         int lid = Integer.parseInt(in.readLine().trim());
         System.out.print("\tYour student id (must be the seller): ");
         int seller = Integer.parseInt(in.readLine().trim());

         int n;
         if (choice == 1) {
            System.out.print("\tNew price: $");
            BigDecimal price = new BigDecimal(in.readLine().trim());
            n = esql.executeUpdate("UPDATE Listing SET price = ? " +
                                   "WHERE lid = ? AND seller_id = ? AND status = 'active'", price, lid, seller);
         } else if (choice == 2) {
            n = esql.executeUpdate("UPDATE Listing SET status = 'cancelled' " +
                                   "WHERE lid = ? AND seller_id = ? AND status = 'active'", lid, seller);
         } else {
            System.out.println("Unrecognized choice!");
            return;
         }//end if
         System.out.println(n == 1 ? "Listing updated."
                                   : "Nothing changed: listing not found, not yours, or no longer active.");
      }catch(Exception e){
         printError(e);
      }
   }//end Query9

   // Q10: register a student (INSERT)
   public static void Query10(TextSwap esql){
      try{
         System.out.print("\tFull name: ");
         String name = in.readLine().trim();
         System.out.print("\tCampus email: ");
         String email = in.readLine().trim();
         if (name.isEmpty() || email.isEmpty()) {
            System.out.println("Name and email are required.");
            return;
         }//end if
         if (!email.toLowerCase().matches("[^@\\s]+@[^@\\s]+\\.edu")) {
            System.out.println("Email must be a campus email ending in .edu (for example name@campus.edu).");
            return;
         }//end if

         int sid = esql.nextId("Student", "sid");
         esql.executeUpdate("INSERT INTO Student (sid, name, email, join_date) " +
                            "VALUES (?, ?, ?, CURRENT_DATE)", sid, name, email);
         System.out.println("Student registered with id " + sid + ".");
      }catch(Exception e){
         printError(e);
      }
   }//end Query10

   // Q11: post a listing (INSERT)
   public static void Query11(TextSwap esql){
      try{
         System.out.print("\tSeller student id: ");
         int seller = Integer.parseInt(in.readLine().trim());
         System.out.print("\tISBN of the book: ");
         String isbn = in.readLine().trim();
         System.out.print("\tAsking price: $");
         BigDecimal price = new BigDecimal(in.readLine().trim());
         System.out.print("\tCondition (good/fair/poor): ");
         String cond = in.readLine().trim().toLowerCase();
         if (isbn.isEmpty() || cond.isEmpty()) {
            System.out.println("ISBN and condition are required.");
            return;
         }//end if

         int lid = esql.nextId("Listing", "lid");
         esql.executeUpdate("INSERT INTO Listing (lid, seller_id, isbn, price, condition, status, posted_date) " +
                            "VALUES (?, ?, ?, ?, ?, 'active', CURRENT_DATE)", lid, seller, isbn, price, cond);
         System.out.println("Listing posted with id " + lid + ".");
      }catch(Exception e){
         printError(e);
      }
   }//end Query11

   // Q12: delete a student (DELETE; blocked if listings/purchases/etc. reference them)
   public static void Query12(TextSwap esql){
      try{
         System.out.print("\tStudent id to delete: ");
         int sid = Integer.parseInt(in.readLine().trim());

         int n = esql.executeUpdate("DELETE FROM Student WHERE sid = ?", sid);
         System.out.println(n == 1 ? "Student " + sid + " deleted."
                                   : "No student with id " + sid + ". Nothing deleted.");
      }catch(Exception e){
         printError(e);
      }
   }//end Query12

   // Q13: remove a wishlist entry (DELETE)
   public static void Query13(TextSwap esql){
      try{
         System.out.print("\tStudent id: ");
         int sid = Integer.parseInt(in.readLine().trim());
         System.out.print("\tISBN to remove: ");
         String isbn = in.readLine().trim();

         int n = esql.executeUpdate("DELETE FROM Wishlist WHERE sid = ? AND isbn = ?", sid, isbn);
         System.out.println(n == 1 ? "Removed from wishlist."
                                   : "That wishlist entry does not exist. Nothing removed.");
      }catch(Exception e){
         printError(e);
      }
   }//end Query13

   // Q14: search students by name or email (blank = list everyone)
   public static void Query14(TextSwap esql){
      try{
         System.out.print("\tName or email contains (blank = all students): ");
         String term = in.readLine().trim();

         String query = "SELECT sid, name, email, join_date " +
                        "FROM Student " +
                        "WHERE name ILIKE ? OR email ILIKE ? " +
                        "ORDER BY sid";

         int rowCount = esql.executeQuery(query, "%" + term + "%", "%" + term + "%");
         System.out.println("total row(s): " + rowCount);
      }catch(Exception e){
         printError(e);
      }
   }//end Query14

   // Q15: add a book to a student's wishlist (INSERT)
   public static void Query15(TextSwap esql){
      try{
         System.out.print("\tStudent id: ");
         int sid = Integer.parseInt(in.readLine().trim());
         System.out.print("\tISBN of the wanted book: ");
         String isbn = in.readLine().trim();
         if (isbn.isEmpty()) {
            System.out.println("ISBN is required.");
            return;
         }//end if

         esql.executeUpdate("INSERT INTO Wishlist (sid, isbn, added_date) " +
                            "VALUES (?, ?, CURRENT_DATE)", sid, isbn);
         System.out.println("Added to wishlist.");
      }catch(Exception e){
         printError(e);
      }
   }//end Query15

   /*
    * Prints a friendly message for a failed operation, then the database's own
    * first line. Matches on the server's message text so it works with any driver.
    **/
   public static void printError(Exception e) {
      if (e instanceof NumberFormatException) {
         System.err.println("Error: please enter a valid number.");
         return;
      }//end if
      String msg = e.getMessage() == null ? "" : e.getMessage();
      String low = msg.toLowerCase();
      String friendly = null;
      if (low.contains("duplicate key")) {
         friendly = "That record already exists (a value that must be unique is duplicated).";
      } else if (low.contains("update or delete on table") && low.contains("foreign key")) {
         friendly = "Cannot delete: other records still reference this one.";
      } else if (low.contains("foreign key")) {
         friendly = "A referenced record does not exist (check the student id, ISBN, or listing id).";
      } else if (low.contains("check constraint")) {
         friendly = "A value is not allowed by the rules (price must be greater than 0, condition must be good, fair, or poor, rating 1-5).";
      } else if (low.contains("not-null") || low.contains("null value")) {
         friendly = "A required value is missing.";
      }//end if
      if (friendly == null) {
         System.err.println("Error: " + msg);
      } else {
         int nl = msg.indexOf('\n');
         System.err.println("Error: " + friendly);
         System.err.println("       (database said: " + (nl > 0 ? msg.substring(0, nl) : msg) + ")");
      }//end if
   }//end printError

   // Q16: leave a review for a purchase (INSERT; DB enforces buyer match, 1-5 rating, 1 review/purchase)
   public static void Query16(TextSwap esql){
      try{
         System.out.print("\tPurchase id: ");
         int pid = Integer.parseInt(in.readLine().trim());
         System.out.print("\tYour student id (must be buyer): ");
         int reviewerId = Integer.parseInt(in.readLine().trim());
         System.out.print("\tRating (1-5): ");
         int rating = Integer.parseInt(in.readLine().trim());
         System.out.print("\tComment (optional, blank for none): ");
         String comment = in.readLine().trim();
         if (comment.isEmpty()) comment = null;

         int rid = esql.nextId("Review", "rid");
         esql.executeUpdate("INSERT INTO Review (rid, pid, reviewer_id, rating, comment) " +
                            "VALUES (?, ?, ?, ?, ?)", rid, pid, reviewerId, rating, comment);
         System.out.println("Review submitted with id " + rid + ".");
      }catch(Exception e){
         printError(e);
      }
   }//end Query16

   // Q17: send a message about a listing (one student must be the listing's seller)
   public static void Query17(TextSwap esql){
      try{
         System.out.print("\tListing id: ");
         int lid = Integer.parseInt(in.readLine().trim());
         System.out.print("\tSender student id: ");
         int senderId = Integer.parseInt(in.readLine().trim());
         System.out.print("\tReceiver student id: ");
         int receiverId = Integer.parseInt(in.readLine().trim());
         System.out.print("\tMessage body: ");
         String body = in.readLine().trim();
         if (body.isEmpty()) {
            System.out.println("Message body cannot be empty.");
            return;
         }//end if

         int seller = esql.sellerOf(lid);
         if (seller == -1) {
            System.out.println("No listing with id " + lid + ".");
            return;
         }//end if
         if (seller != senderId && seller != receiverId) {
            System.out.println("Either the sender or receiver must be the seller of listing " + lid + ".");
            return;
         }//end if

         int mid = esql.nextId("Message", "mid");
         esql.executeUpdate("INSERT INTO Message (mid, sender_id, receiver_id, lid, body, sent_date) " +
                            "VALUES (?, ?, ?, ?, ?, CURRENT_TIMESTAMP)", mid, senderId, receiverId, lid, body);
         System.out.println("Message sent with id " + mid + ".");
      }catch(Exception e){
         printError(e);
      }
   }//end Query17
}//end TextSwap