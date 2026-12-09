export CLASSPATH=.:$PWD/pg73jdbc3.jar
javac TextSwap.java
java TextSwap postgres ${PGPORT:-36667} $USER