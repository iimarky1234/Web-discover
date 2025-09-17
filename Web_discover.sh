#!/bin/bash -p
domain_name="$1"
url="https://${domain_name}"

function host_result(){
	echo -e "[*] Processing host"
	host_re=$(host ${domain_name})
	echo "${host_re}" > "./log/host.txt"
}

function nslookup_result(){
	echo -e "[*] Processing nslookup"
	nslookup_re=$(nslookup ${domain_name})
	echo "${nslookup_re}" > "./log/nslookup.txt"
}

function dnsrecon_result(){
	 echo -e "[*] Processing dnsrecon"
	dnsrecon_re=$(dnsrecon -d ${domain_name})
	echo "${dnsrecon_re}" > "./log/dnsrecon.txt"
}	

function dig_result(){
	 echo -e "[*] Processing dig"
	dig_re=$(dig ${domain_name})
	echo "${dig_re}" > "./log/dig.txt"
}

function wafw00f_result(){
	 echo -e "[*] Processing wafw00f"
	wafw00f_re=$(wafw00f ${url})
	echo "${wafw00f_re}" > "./log/wafw00f.txt"
}

function whois_result(){
	 echo -e "[*] Processing whois"
	whois_re=$(whois ${domain_name})
	echo "${whois_re}" > "./log/whois.txt"
}

function whatweb_result(){
	 echo -e "[*] Processing whatweb"
	whatweb_re=$(whatweb ${domain_name})
	echo "${whatweb_re}" > "./log/whatweb.txt"
}

function sublist3r_result(){
	echo -e "[*] Processing sublist3r"
	sublist3r_re=$(sublist3r -d ${domain_name})
	echo "${sublist3r_re}" > "./log/sublist3r_re.txt"
}

function TheHarvester(){
	echo -e ""
	TheHarvester_re=$(theHarvester -d ${url} -b [unknown])

}

function zone_transfer(){
	#ns=$(dnsrecon -d ${domain_name} | grep -w 'NS' | awk {'print $3'})
		ns=$(dig +nocomment "${domain_name}" ns | grep -v ';;' | grep -v ';' | awk '{ print $5 }')
		readarray -t ns_list <<< "$ns"
		mkdir NS
		for i in ${ns_list[@]};
		do
			mkdir "./NS/${i}"
			axfr_re=$(dig axfr ${domain_name} @${i})
			echo "${axfr_re}" > "./NS/${i}/result.txt"
		done
}

function subdomain_scan(){
	mkdir "subdomain"
	#cd "subdomain"
	if [ ["${mode}" -eq "passive"] ]; then
		sublist3r_result
		subdomain_result=$(grep -v "[-]" "./log/sublist3r_re.txt" | grep '${domain_name}')
		readarray -t subdomain_list <<< "$subdomain_result"
		for i in ${subdomain_list[@]};
		do
			mkdir "./subdomain/${i}"
		done
	else
		echo -e -n "Wordlist Path:"
		read worldlist_path
		gobuster_result=$(gobuster dns -d ${domain_name} -w )
	fi
}

check_dir=$(ls | grep "${domain_name}")

#: << 'COMMENT'
#Add +1 for new same directory

if [[ "${check_dir}" = "" ]]; then
	mkdir "${domain_name}_scan_result"
else
	check_num=$(${check_dir} | sed "s/${domain_name}_scan_result//")
	new_num=$((${check_num}+1))
	mkdir ${domain_name}_scan_result${new_num}
fi

#COMMENT

if [[ "${check_dir}" = "" ]]; then
	mkdir "${domain_name}_scan_result"
fi
cd "${domain_name}_scan_result"

time_date=$(timedatectl show | grep 'TimeUSec' | awk {'print $2,$3'})
mkdir "${time_date}"
cd "${time_date}"	

mkdir log
#ip_addresss
#check_dir1=$(ls | grep "result_scan")

#if [[ "${check_dir1}" != 'result_scan' ]]; then 
#	mkdir result_scan
#fi

#cd result_scan
#host_result
#nslookup_result
#dnsrecon_result
#dig_result
#whois_result
#whatweb_result
#wafw00f_result
zone_transfer
sublist3r_result
