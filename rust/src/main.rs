use actix_web::{web, App, HttpResponse, HttpServer};
use serde_json::json;

async fn health() -> HttpResponse {
    HttpResponse::Ok().json(json!({"status": "ok", "runtime": "rust", "pid": std::process::id()}))
}

async fn work() -> HttpResponse {
    let items: Vec<serde_json::Value> = (0..10)
        .map(|i| json!({"key": format!("k{}", i), "value": rand::random::<f64>()}))
        .collect();
    HttpResponse::Ok().json(json!({"id": format!("{:x}", rand::random::<u64>()), "items": items}))
}

#[actix_web::main]
async fn main() -> std::io::Result<()> {
    let port: u16 = std::env::var("PORT").unwrap_or_else(|_| "3004".to_string()).parse().unwrap();
    println!("rust ready :{} pid={}", port, std::process::id());
    HttpServer::new(|| App::new().route("/health", web::get().to(health)).route("/work", web::post().to(work)))
        .bind(("0.0.0.0", port))?
        .run()
        .await
}
