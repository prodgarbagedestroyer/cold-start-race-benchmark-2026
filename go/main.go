package main

import (
	"encoding/json"
	"fmt"
	"math/rand"
	"net/http"
	"os"
	"time"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "3003"
	}

	http.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(map[string]any{"status": "ok", "runtime": "go", "pid": os.Getpid(), "ts": time.Now().UnixMilli()})
	})

	http.HandleFunc("/work", func(w http.ResponseWriter, r *http.Request) {
		items := make([]map[string]any, 10)
		for i := range items {
			items[i] = map[string]any{"key": fmt.Sprintf("k%d", i), "value": rand.Float64()}
		}
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(map[string]any{"id": fmt.Sprintf("%x", rand.Int63()), "items": items})
	})

	fmt.Printf("go ready :%s pid=%d\n", port, os.Getpid())
	http.ListenAndServe(":"+port, nil)
}
