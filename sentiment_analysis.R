
library(readxl)
library(e1071)
set.seed(123)

data <- as.data.frame(read_excel("Workbook1.xlsx"))[, 1:3]
names(data) <- c("word", "polarity", "score")
data <- na.omit(data)

normalize <- function(x) {
  x <- gsub("[\u064B-\u0652\u0640]", "", x)    
  x <- gsub("[أإآ]", "ا", x)
  x <- gsub("ى", "ي", x)
  x <- gsub("ة", "ه", x)
  trimws(gsub("\\s+", " ", x))
}
data$word <- normalize(data$word)
data <- data[!duplicated(data$word), ]

wrong <- with(data, (polarity == "Positive" & score <= 0) |
                (polarity == "Negative" & score >= 0) |
                (polarity == "Neutral"  & score != 0))
cat("كلمات غير متناسقة:\n"); print(data[wrong, ])
data$polarity <- factor(data$polarity, levels = c("Negative", "Neutral", "Positive"))

ngrams <- function(w) {
  s <- paste0("_", w, "_")
  unlist(lapply(2:3, function(n) {
    if (nchar(s) < n) return(character(0))
    substring(s, 1:(nchar(s) - n + 1), n:nchar(s))
  }))
}

build_vocab <- function(words) {
  tab <- table(unlist(lapply(words, function(w) unique(ngrams(w)))))
  names(tab)[tab >= 2]
}

to_matrix <- function(words, vocab) {
  m <- t(vapply(words, function(w) as.numeric(vocab %in% ngrams(w)),
                numeric(length(vocab))))
  colnames(m) <- paste0("f", seq_along(vocab))
  m
}

to_factors <- function(m) {  
  d <- as.data.frame(m)
  d[] <- lapply(d, factor, levels = c(0, 1))
  d
}

k <- 5
folds <- integer(nrow(data))
for (cl in levels(data$polarity)) {          
  i <- which(data$polarity == cl)
  folds[i] <- sample(rep_len(1:k, length(i)))
}

pred_nb <- pred_svm <- data$polarity
for (f in 1:k) {
  tr <- folds != f
  te <- folds == f
  vocab <- build_vocab(data$word[tr])        
  Xtr <- to_matrix(data$word[tr], vocab)
  Xte <- to_matrix(data$word[te], vocab)
  
  nb <- naiveBayes(to_factors(Xtr), data$polarity[tr], laplace = 1)
  pred_nb[te] <- predict(nb, to_factors(Xte))
  
  sv <- svm(Xtr, data$polarity[tr], kernel = "linear", cost = 1, scale = FALSE)
  pred_svm[te] <- predict(sv, Xte)
}

evaluate <- function(pred, name) {
  cm <- table(Reel = data$polarity, Predit = pred)
  precision <- diag(cm) / pmax(colSums(cm), 1)
  recall    <- diag(cm) / rowSums(cm)
  f1 <- ifelse(precision + recall == 0, 0, 2 * precision * recall / (precision + recall))
  cat("\n=====", name, "=====\n"); print(cm)
  cat("Accuracy:", round(sum(diag(cm)) / sum(cm), 3),
      " | Macro-F1:", round(mean(f1), 3), "\n")
}
evaluate(pred_nb, "Naive Bayes")
evaluate(pred_svm, "SVM")
cat("\nBaseline (الفئة الأكثر تكراراً):",
    round(max(table(data$polarity)) / nrow(data), 3), "\n")

vocab <- build_vocab(data$word)
model <- svm(to_matrix(data$word, vocab), data$polarity,
             kernel = "linear", cost = 1, scale = FALSE)


lex <- setNames(data$score, data$word)


trouver <- function(w) {
  sans_al <- sub("^ال", "", w)
  cand <- c(w, sans_al,
            sub("ها$", "", w), sub("ه$", "", w),
            sub("ها$", "", sans_al), sub("ه$", "", sans_al))
  cand <- cand[nchar(cand) >= 2 & cand %in% names(lex)]
  if (length(cand) > 0) cand[1] else NA_character_
}

analyse <- function(sentence) {
  tokens <- strsplit(normalize(sentence), " ")[[1]]
  total <- 0
  i <- 1
  while (i <= length(tokens)) {
    found <- FALSE
    for (len in min(4, length(tokens) - i + 1):1) {    
      expr <- paste(tokens[i:(i + len - 1)], collapse = " ")
      if (expr %in% names(lex)) {
        total <- total + lex[[expr]]
        i <- i + len
        found <- TRUE
        break
      }
    }
    if (!found) {
      w <- trouver(tokens[i])
      if (!is.na(w)) total <- total + lex[[w]]     
      i <- i + 1
    }
  }
  label <- if (total > 0) "Positive" else if (total < 0) "Negative" else "Neutral"
  data.frame(sentence = sentence, score = total, result = label)
}

print(do.call(rbind, lapply(c("تهبل عسل", "بشعة خماج", "ماعجبنيش"), analyse)))



afficher <- function(sentence) {
  tokens <- strsplit(normalize(sentence), " ")[[1]]
  rows <- list()
  i <- 1
  while (i <= length(tokens)) {
    len <- min(4, length(tokens) - i + 1)
    while (len > 1 && !(paste(tokens[i:(i + len - 1)], collapse = " ") %in% names(lex)))
      len <- len - 1
    expr <- paste(tokens[i:(i + len - 1)], collapse = " ")
    rows[[length(rows) + 1]] <- data.frame(
      word   = expr,
      score  = analyse(expr)$score,
      source = if (expr %in% names(lex) || !is.na(trouver(expr)))
        "Lexique" else "غير موجودة")
    i <- i + len
  }
  d <- do.call(rbind, rows)
  total <- sum(d$score)
  result <- if (total > 0) "Positive" else
    if (total < 0) "Negative" else "Neutral"
  
  cat("\n========================================\n")
  cat(" الجملة :", sentence, "\n")
  cat("----------------------------------------\n")
  print(d, row.names = FALSE)
  cat("----------------------------------------\n")
  cat(" Score  :", total, "\n")
  cat(" Result :", result, "\n")
  cat("========================================\n")
  
  colors <- ifelse(d$score > 0, "seagreen", ifelse(d$score < 0, "tomato", "gray"))
  try({                    
    barplot(d$score, names.arg = d$word, col = colors, ylim = c(-3, 3),
            main = paste("Score =", total), ylab = "Score")
    abline(h = 0)
  }, silent = TRUE)
  invisible(d)
}
