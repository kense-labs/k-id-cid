import std;
import id_cid from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let sizes = [0, 1, 2, 3, 7, 31, 32, 55, 56, 57, 63, 64, 65, 127, 128, 129, 1024];
    let answers = ["bafkreihdwdcefgh4dqkjv67uzcmw7ojee6xedzdetojuzjevtenxquvyku", "bafkreidogqfzz75tpkmjzjke425xqcrmpcib2p5tg44hnbirumdbpl5adu", "bafkreifucp2h2e7of7tmqrns5ykbv6a55bmn6twfjgsyw6lqxolgiw6i2i", "bafkreifojmzibzlof6xyh5auu3r5vpu5l67brf3fitaf73isdlglqw2t7q", "bafkreicxgvnmgmb4cshrdlxxzmlzivvzemwn4m5iddp5ulbpzojsk5e2nm", "bafkreicpepbmvdc4syxfbtjr4iq37nwqvxfbsei5zkhayyszr7yunxizyq", "bafkreiddbxgsszwegntjcesujc53ew2p6qjkjhdtfwzmrk6bxbmbxvyq3u", "bafkreicgh2zi44xyfyfjnqfezrjwsdcxckargh3hfkrctygullszwwmlle", "bafkreig2flsnnm3hjdzkgghshz5ldx67iwwnzhietpma4wo6qktarfpvmi", "bafkreibp45a27aa4yi4gakwa5rvhwdb2rkd4p7d5p4bkh7qd2has5lcnr4", "bafkreibjv4tin7ktg5fdnmeem2kmynbbo7scruleouk7a6dyjvu43opera", "bafkreih55k42z43ranrl2jsyzxe2fhuptr2x7t4ycfqdvdcepti5sfirba", "bafkreicl7uwiw3y65r5cv7vuroju5zfsnfayeat6nuh4a5ihj4x2xmyxqe", "bafkreieszih2mzi64l4xxcclojdkkyx2oesq73pp4xv7e4gtdrkgx7vjoy", "bafkreichd64uhkrdyui7n5zprulffwoiqdh2hevnqbidcicuo4b6k2rl4u", "bafkreicqthdkkyqd7fuh67jt6s756v3nghojd5vwsxwouofso4gioyyrgu", "bafkreidylmdvd7bmkpobjjgohwaa42ppttqqbhvte7gpiwfp4cocilbgze"];
    var k = 0;
    for j in 17 {
        var bytes = str(""); for i in sizes[j] { bytes.push((i % 256) as u8); }
        for mode in 5 {
            var text = str(answers[j]); if mode == 1 { text[0] = 66; } if mode == 2 { text[2] = 33; } if mode == 3 { text[1] = 99; } if mode == 4 { text[58] = 98; }
            var out = str("!"); let rc = id_cid::decode(text, out); let want = mode == 0;
            var ok = rc == (if mode == 3 { 3 } else { 2 }) && out[..] == "!";
            if want { var encoded = str(""); ok = out.len == 33 && id_cid::content_id(bytes, 85, encoded) == 0 && encoded[..] == answers[j] && id_cid::verify_content(text, bytes) == 0; }
            law(k, want, rc == 0, ok); k += 1;
        }
    }
    var raw36: u8[36] = [0; 36];
    let ok_tb = id_cid::to_bytes(answers[0], raw36) == 0;
    var fb = str("");
    let ok_fb = id_cid::from_bytes(raw36, fb) == 0;
    var fd = str("");
    let ok_fd = id_cid::from_digest(raw36[4..36], 85, fd) == 0;
    law(85, true, ok_tb && ok_fb && ok_fd, fb[..] == answers[0] && fd[..] == answers[0] && id_cid::is_valid(answers[0]) && id_cid::codec_of(answers[0]) == 85);
}
