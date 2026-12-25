"""Tiny random models with a small tokenizer, to run the tests on a CPU: python tiny_models.py QUESTIONS.json OUT_DIR"""
import json, sys
from tokenizers import Tokenizer,models,pre_tokenizers,decoders,trainers
from transformers import PreTrainedTokenizerFast,Qwen2Config,Qwen2ForCausalLM,Qwen3Config,Qwen3ForCausalLM
import torch
t=Tokenizer(models.BPE()); t.pre_tokenizer=pre_tokenizers.ByteLevel(add_prefix_space=False); t.decoder=decoders.ByteLevel()
texts=[q["prompt"] for q in json.load(open(sys.argv[1]))]+["Yes No "*50]
t.train_from_iterator(texts,trainers.BpeTrainer(vocab_size=600,special_tokens=["<|endoftext|>","<|im_start|>","<|im_end|>"],initial_alphabet=pre_tokenizers.ByteLevel.alphabet()))
tok=PreTrainedTokenizerFast(tokenizer_object=t,eos_token="<|im_end|>",pad_token="<|endoftext|>")
tok.chat_template="{% for m in messages %}<|im_start|>{{ m.role }}\n{{ m.content }}<|im_end|>\n{% endfor %}{% if add_generation_prompt %}<|im_start|>assistant\n{% endif %}"
torch.manual_seed(0)
kw=dict(vocab_size=len(tok),hidden_size=32,intermediate_size=64,num_hidden_layers=2,num_attention_heads=4,num_key_value_heads=2,max_position_embeddings=8192,eos_token_id=tok.eos_token_id,pad_token_id=tok.pad_token_id)
for name, m in [("policy", Qwen2ForCausalLM(Qwen2Config(**kw))), ("judge", Qwen3ForCausalLM(Qwen3Config(**kw, head_dim=8)))]:
    m.lm_head.weight.data *= 20     # a random output layer is so flat that no training of the layers below could move it
    m.save_pretrained(f"{sys.argv[2]}/{name}")
    tok.save_pretrained(f"{sys.argv[2]}/{name}")
