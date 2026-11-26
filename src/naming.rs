mod custom_server;
use courierust::courierust_crypto::base64;
use hbb_common::ResultType;
use custom_server::*;

fn gen_name(lic: &CustomServer) -> ResultType<String> {
    let json = nextjson::to_vec(lic).map_err(|e| hbb_common::anyhow::anyhow!("{e}"))?;
    let tmp = base64::encode_url_no_pad(&json);
    Ok(tmp.chars().rev().collect())
}

fn main() {
    let args: Vec<_> = std::env::args().skip(1).collect();
    let api = args.get(2).cloned().unwrap_or_default();
    let relay = args.get(3).cloned().unwrap_or_default();
    if args.len() >= 2 {
        match gen_name(&CustomServer {
            key: args[0].clone(),
            host: args[1].clone(),
            api,
            relay,
        }) {
            Ok(name) => println!("rustviewer--{}.exe", name),
            Err(e) => println!("{:?}", e),
        }
    }
    if args.len() == 1 {
        println!("{:?}", get_custom_server_from_string(&args[0]));
    }
}
