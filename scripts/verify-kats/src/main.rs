//! Independent KAT verifier for the ACSIP .bin envelope (T1.2).
//!
//! Modes:
//!   default   Verify all `docs/spec/test-vectors/kat-*.json`.
//!             Exit 0 if all match, non-zero with a per-KAT, per-field,
//!             per-offset error if any mismatch.
//!   --seed    Fill `null` derived fields. Never overwrites a non-null
//!             value. Refuses to run when `CI` is set.
//!
//! This is the independent check that the spec and libsodium agree.
//! Do not weaken the fail path.

use std::env;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::ExitCode;

use serde_json::{json, Value};

struct EnvelopeInputs<'a> {
    ephemeral_sk: &'a [u8; 32],
    recipient_pk: &'a [u8; 32],
    ksym: &'a [u8; 32],
    payload_nonce: &'a [u8; 24],
    plaintext: &'a [u8],
    timestamp: u64,
    version: u64,
    flags: u64,
}

fn main() -> ExitCode {
    let mut kats_dir = String::from("docs/spec/test-vectors");
    let mut seed = false;
    let mut args = env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--seed" => seed = true,
            "--dir" => match args.next() {
                Some(d) => kats_dir = d,
                None => return usage("--dir requires a path"),
            },
            "-h" | "--help" => {
                println!("usage: verify-kats [--seed] [--dir PATH]");
                return ExitCode::SUCCESS;
            }
            other => return usage(&format!("unknown argument: {other}")),
        }
    }

    if seed && env::var("CI").is_ok() {
        eprintln!("error: --seed must not run in CI");
        return ExitCode::from(2);
    }

    if unsafe { libsodium_sys::sodium_init() } < 0 {
        eprintln!("error: sodium_init failed");
        return ExitCode::from(2);
    }

    let mut files = match collect_json(&kats_dir) {
        Ok(f) => f,
        Err(e) => {
            eprintln!("error: {e}");
            return ExitCode::from(2);
        }
    };
    files.sort();

    if files.is_empty() {
        eprintln!("error: no kat-*.json under {kats_dir}");
        return ExitCode::from(2);
    }

    let mut failures = 0usize;
    for path in &files {
        if let Err(e) = process_one(path, seed) {
            eprintln!("{}: {}", path.display(), e);
            failures += 1;
        }
    }

    if failures > 0 {
        eprintln!("\n{failures} of {} KATs failed", files.len());
        return ExitCode::FAILURE;
    }
    println!("all {} KATs OK", files.len());
    ExitCode::SUCCESS
}

fn usage(msg: &str) -> ExitCode {
    eprintln!("{msg}");
    eprintln!("usage: verify-kats [--seed] [--dir PATH]");
    ExitCode::from(2)
}

fn collect_json(dir: &str) -> Result<Vec<PathBuf>, String> {
    let rd = fs::read_dir(dir).map_err(|e| format!("cannot read {dir}: {e}"))?;
    Ok(rd
        .filter_map(|e| e.ok())
        .map(|e| e.path())
        .filter(|p| p.extension().is_some_and(|x| x == "json"))
        .collect())
}

fn process_one(path: &Path, seed: bool) -> Result<(), String> {
    let src = fs::read_to_string(path).map_err(|e| format!("read: {e}"))?;
    let mut v: Value = serde_json::from_str(&src).map_err(|e| format!("parse JSON: {e}"))?;

    let name = v
        .get("name")
        .and_then(Value::as_str)
        .ok_or("missing 'name'")?
        .to_string();

    let ephemeral_sk = fixed::<32>(&v, "ephemeral_sk_hex", 32)?;
    let recipient_sk = fixed::<32>(&v, "recipient_sk_hex", 32)?;
    let plaintext = hex_any(&v, "plaintext_hex")?;
    let ksym = fixed::<32>(&v, "ksym_hex", 32)?;
    let payload_nonce = fixed::<24>(&v, "payload_nonce_hex", 24)?;
    let timestamp = u64_field(&v, "timestamp_unix")?;
    let version = u64_field(&v, "version")?;
    let flags = u64_field(&v, "flags")?;
    let reserved = hex_any(&v, "reserved_hex")?;

    if reserved.len() != 26 {
        return Err(format!(
            "{name}: reserved_hex must be 26 bytes, got {}",
            reserved.len()
        ));
    }
    if version != 1 {
        return Err(format!("{name}: version must be 1, got {version}"));
    }
    if flags != 0 {
        return Err(format!("{name}: flags must be 0, got {flags}"));
    }
    if reserved.iter().any(|&b| b != 0) {
        return Err(format!("{name}: reserved_hex must be all zero"));
    }

    let recipient_pk = scalarmult_base(&recipient_sk);
    let ephemeral_pk = scalarmult_base(&ephemeral_sk);

    check_or_seed(
        &mut v,
        "recipient_pk_hex",
        &recipient_pk,
        seed,
        |want, got| {
            format!(
                "{name}: recipient_pk_hex mismatch\n  computed={}\n  stored  ={}",
                hex::encode(got),
                hex::encode(want)
            )
        },
    )?;

    if v.get("ephemeral_pk_hex").is_some() {
        check_or_seed(
            &mut v,
            "ephemeral_pk_hex",
            &ephemeral_pk,
            seed,
            |want, got| {
                format!(
                    "{name}: ephemeral_pk_hex mismatch\n  computed={}\n  stored  ={}",
                    hex::encode(got),
                    hex::encode(want)
                )
            },
        )?;
    }

    let envelope = build_envelope(EnvelopeInputs {
        ephemeral_sk: &ephemeral_sk,
        recipient_pk: &recipient_pk,
        ksym: &ksym,
        payload_nonce: &payload_nonce,
        plaintext: &plaintext,
        timestamp,
        version,
        flags,
    });

    match v.get("envelope_hex").and_then(Value::as_str) {
        Some(s) => {
            let stored =
                hex::decode(s).map_err(|e| format!("{name}: envelope_hex invalid hex: {e}"))?;
            if stored != envelope {
                return Err(diff_envelope(&name, &stored, &envelope));
            }
        }
        None if seed => {
            v["envelope_hex"] = Value::String(hex::encode(&envelope));
        }
        None => return Err(format!("{name}: envelope_hex is null; run with --seed")),
    }

    if v.get("expected_parse").is_none_or(Value::is_null) {
        if seed {
            v["expected_parse"] = json!({
                "n_key": 80u64,
                "n_payload": (24 + plaintext.len() + 16) as u64,
                "plaintext_len": plaintext.len() as u64,
                "timestamp": timestamp,
                "version": version,
                "flags": flags,
                "reserved_must_be_zero": true,
            });
        } else {
            return Err(format!("{name}: expected_parse is null; run with --seed"));
        }
    } else {
        check_expected_parse(
            &name,
            &v["expected_parse"],
            &plaintext,
            timestamp,
            version,
            flags,
        )?;
    }

    if seed {
        let pretty = serde_json::to_string_pretty(&v).map_err(|e| format!("serialize: {e}"))?;
        fs::write(path, pretty + "\n").map_err(|e| format!("write: {e}"))?;
    }
    Ok(())
}

fn check_expected_parse(
    name: &str,
    ep: &Value,
    plaintext: &[u8],
    timestamp: u64,
    version: u64,
    flags: u64,
) -> Result<(), String> {
    let want_n_key = ep
        .get("n_key")
        .and_then(Value::as_u64)
        .ok_or_else(|| format!("{name}: expected_parse.n_key missing"))?;
    if want_n_key != 80 {
        return Err(format!(
            "{name}: expected_parse.n_key must be 80, got {want_n_key}"
        ));
    }
    let n_payload = (24 + plaintext.len() + 16) as u64;
    let want = ep.get("n_payload").and_then(Value::as_u64).unwrap_or(0);
    if want != n_payload {
        return Err(format!(
            "{name}: expected_parse.n_payload want {n_payload}, got {want}"
        ));
    }
    let want = ep.get("plaintext_len").and_then(Value::as_u64).unwrap_or(0);
    if want != plaintext.len() as u64 {
        return Err(format!(
            "{name}: expected_parse.plaintext_len want {}, got {want}",
            plaintext.len()
        ));
    }
    let want = ep.get("timestamp").and_then(Value::as_u64).unwrap_or(0);
    if want != timestamp {
        return Err(format!(
            "{name}: expected_parse.timestamp want {timestamp}, got {want}"
        ));
    }
    let want = ep.get("version").and_then(Value::as_u64).unwrap_or(0);
    if want != version {
        return Err(format!(
            "{name}: expected_parse.version want {version}, got {want}"
        ));
    }
    let want = ep.get("flags").and_then(Value::as_u64).unwrap_or(0);
    if want != flags {
        return Err(format!(
            "{name}: expected_parse.flags want {flags}, got {want}"
        ));
    }
    let want = ep
        .get("reserved_must_be_zero")
        .and_then(Value::as_bool)
        .unwrap_or(false);
    if !want {
        return Err(format!(
            "{name}: expected_parse.reserved_must_be_zero must be true"
        ));
    }
    Ok(())
}

fn check_or_seed<F>(
    v: &mut Value,
    key: &str,
    computed: &[u8; 32],
    seed: bool,
    mk_err: F,
) -> Result<(), String>
where
    F: FnOnce(&[u8], &[u8]) -> String,
{
    match v.get(key).and_then(Value::as_str) {
        Some(s) => {
            let stored = hex::decode(s).map_err(|e| format!("{key} invalid hex: {e}"))?;
            if stored != computed {
                return Err(mk_err(&stored, computed));
            }
            Ok(())
        }
        None if seed => {
            v[key] = Value::String(hex::encode(computed));
            Ok(())
        }
        None => Err(format!("{key} is null; run with --seed")),
    }
}

fn build_envelope(inp: EnvelopeInputs<'_>) -> Vec<u8> {
    let EnvelopeInputs {
        ephemeral_sk,
        recipient_pk,
        ksym,
        payload_nonce,
        plaintext,
        timestamp,
        version,
        flags,
    } = inp;
    let mut s = [0u8; 32];
    unsafe {
        libsodium_sys::crypto_scalarmult_curve25519(
            s.as_mut_ptr(),
            ephemeral_sk.as_ptr(),
            recipient_pk.as_ptr(),
        );
    }

    let zero16 = [0u8; 16];
    let mut k_seal = [0u8; 32];
    unsafe {
        libsodium_sys::crypto_core_hchacha20(
            k_seal.as_mut_ptr(),
            zero16.as_ptr(),
            s.as_ptr(),
            std::ptr::null(),
        );
    }

    let ephemeral_pk = scalarmult_base(ephemeral_sk);
    let mut seal_nonce = [0u8; 24];
    let mut input = Vec::with_capacity(64);
    input.extend_from_slice(&ephemeral_pk);
    input.extend_from_slice(recipient_pk);
    unsafe {
        libsodium_sys::crypto_generichash(
            seal_nonce.as_mut_ptr(),
            24,
            input.as_ptr(),
            input.len() as u64,
            std::ptr::null(),
            0,
        );
    }

    let mut c_key_aead = vec![0u8; 32 + 16];
    let mut c_key_aead_len: u64 = c_key_aead.len() as u64;
    unsafe {
        libsodium_sys::crypto_aead_xchacha20poly1305_ietf_encrypt(
            c_key_aead.as_mut_ptr(),
            &mut c_key_aead_len,
            ksym.as_ptr(),
            32,
            std::ptr::null(),
            0,
            std::ptr::null(),
            seal_nonce.as_ptr(),
            k_seal.as_ptr(),
        );
    }

    let mut c_key = Vec::with_capacity(80);
    c_key.extend_from_slice(&ephemeral_pk);
    c_key.extend_from_slice(&c_key_aead);

    let mut aead_out = vec![0u8; plaintext.len() + 16];
    let mut aead_out_len: u64 = aead_out.len() as u64;
    unsafe {
        libsodium_sys::crypto_aead_xchacha20poly1305_ietf_encrypt(
            aead_out.as_mut_ptr(),
            &mut aead_out_len,
            plaintext.as_ptr(),
            plaintext.len() as u64,
            std::ptr::null(),
            0,
            std::ptr::null(),
            payload_nonce.as_ptr(),
            ksym.as_ptr(),
        );
    }
    let mut c_payload = Vec::with_capacity(24 + aead_out.len());
    c_payload.extend_from_slice(payload_nonce);
    c_payload.extend_from_slice(&aead_out);

    let mut env = Vec::with_capacity(64 + c_key.len() + c_payload.len());
    env.extend_from_slice(b"ACSI");
    env.push(version as u8);
    env.push(flags as u8);
    env.extend_from_slice(&[0, 0]);
    env.extend_from_slice(&(c_key.len() as u64).to_be_bytes());
    env.extend_from_slice(&(c_payload.len() as u64).to_be_bytes());
    env.extend_from_slice(&(plaintext.len() as u64).to_be_bytes());
    env.extend_from_slice(&timestamp.to_be_bytes());
    env.extend_from_slice(&[0u8; 24]);
    env.extend_from_slice(&c_key);
    env.extend_from_slice(&c_payload);
    env
}

fn diff_envelope(name: &str, stored: &[u8], computed: &[u8]) -> String {
    let mut msg = format!("{name}: envelope_hex mismatch");
    let common = stored.len().min(computed.len());
    for i in 0..common {
        if stored[i] != computed[i] {
            msg.push_str(&format!(
                "\n  first difference at byte offset {i}: stored=0x{:02x} computed=0x{:02x}",
                stored[i], computed[i]
            ));
            break;
        }
    }
    if stored.len() != computed.len() {
        msg.push_str(&format!(
            "\n  length differs: stored={} computed={}",
            stored.len(),
            computed.len()
        ));
    }
    msg
}

fn scalarmult_base(sk: &[u8; 32]) -> [u8; 32] {
    let mut pk = [0u8; 32];
    unsafe {
        libsodium_sys::crypto_scalarmult_curve25519_base(pk.as_mut_ptr(), sk.as_ptr());
    }
    pk
}

fn fixed<const N: usize>(v: &Value, key: &str, len: usize) -> Result<[u8; N], String> {
    let b = hex_any(v, key)?;
    if b.len() != len {
        return Err(format!("{key}: expected {len} bytes, got {}", b.len()));
    }
    Ok(b.try_into().unwrap())
}

fn hex_any(v: &Value, key: &str) -> Result<Vec<u8>, String> {
    let s = v
        .get(key)
        .and_then(Value::as_str)
        .ok_or_else(|| format!("{key}: missing or non-string"))?;
    hex::decode(s).map_err(|e| format!("{key}: invalid hex: {e}"))
}

fn u64_field(v: &Value, key: &str) -> Result<u64, String> {
    v.get(key)
        .and_then(Value::as_u64)
        .ok_or_else(|| format!("{key}: missing or not a u64"))
}
